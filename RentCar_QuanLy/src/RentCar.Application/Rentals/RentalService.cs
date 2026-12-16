using Microsoft.EntityFrameworkCore;
using RentCar.Application.Abstractions;
using RentCar.Domain.Common;
using RentCar.Domain.Entities;
using RentCar.Domain.Enums;
using RentCar.Domain.Pricing;
using RentCar.Domain.Rules;

namespace RentCar.Application.Rentals;

///          
                                                                                                     
                                                                                                                    
              
public sealed class RentalService(IAppDbContext db)
{
    public Task<RentalRequest> CreateRequestAsync(int customerId, int? createdById, int vehicleId,
        DateTime startAt, DateTime endAt, int pickupLocationId, int returnLocationId, CancellationToken ct = default) =>
        CreateRequestAsync(customerId, createdById, [new RequestedVehicle(vehicleId, false)], startAt, endAt, pickupLocationId, returnLocationId, ct);

    public async Task<RentalRequest> CreateRequestAsync(int customerId, int? createdById,
        IReadOnlyList<RequestedVehicle> requested, DateTime startAt, DateTime endAt,
        int pickupLocationId, int returnLocationId, CancellationToken ct = default)
    {
        var now = VietnamTime.Now;
        BookingRules.ValidateWindow(startAt, endAt);
        if (startAt <= now) throw new DomainException("Thời điểm nhận xe phải sau hiện tại.");
        if (requested.Count == 0 || requested.Select(x => x.VehicleId).Distinct().Count() != requested.Count)
            throw new DomainException("Danh sách xe phải có ít nhất một xe và không được lặp xe.");
        var ids = requested.Select(x => x.VehicleId).ToArray();
        var cars = await db.Vehicles.AsNoTracking().Where(v => ids.Contains(v.Id)).ToListAsync(ct);
        if (cars.Count != ids.Length) throw new DomainException("Có xe không tồn tại.", 404);
        if (cars.Any(v => v.Status is VehicleStatus.Maintenance or VehicleStatus.Retired))
            throw new DomainException("Có xe đang bảo trì hoặc ngừng kinh doanh.", 409);
        if (requested.Any(x => x.WithDriver && cars.Single(v => v.Id == x.VehicleId).Seats <= 2))
            throw new DomainException("Chỉ xe trên 2 chỗ mới hỗ trợ kèm tài xế.");
        var expected = pickupLocationId == returnLocationId ? 1 : 2;
        if (await db.PickupLocations.CountAsync(p => p.IsActive && (p.Id == pickupLocationId || p.Id == returnLocationId), ct) != expected)
            throw new DomainException("Điểm nhận hoặc trả không hợp lệ.");
        var available = await db.AvailableVehicleIdsAsync(startAt, endAt, ct);
        if (ids.Any(id => !available.Contains(id))) throw new DomainException("Có xe không trống lịch đã chọn.", 409);
        var request = new RentalRequest
        {
            CustomerId = customerId, CreatedById = createdById, StartAt = startAt, EndAt = endAt,
            PickupLocationId = pickupLocationId, ReturnLocationId = returnLocationId,
            Status = RentalRequestStatus.Pending, CreatedAt = now, HoldUntil = now.AddHours(BookingRules.HoldHours),
            Lines = requested.Select(x => new RentalRequestLine
            {
                VehicleId = x.VehicleId, WithDriver = x.WithDriver, DriverDailyFee = x.WithDriver ? 1_000_000m : 0m
            }).ToList()
        };
        db.RentalRequests.Add(request);
        await db.SaveChangesAsync(ct);
        return request;
    }

    ///          
                                                                                                                   
                                                                                                                            
                  
    public async Task<RentalRequest> CreateRequestForCustomerAsync(int staffId, string? customerKey, int vehicleId,
        DateTime startAt, DateTime endAt, int pickupLocationId, int returnLocationId, CancellationToken ct = default)
    {
        var customer = await FindCustomerForBookingAsync(customerKey, ct);

        await using var tx = await db.BeginTransactionAsync(ct);
        try
        {
            var request = await CreateRequestAsync(customer.Id, staffId, vehicleId, startAt, endAt,
                pickupLocationId, returnLocationId, ct);

            db.AuditLogs.Add(new AuditLog
            {
                ActorId = staffId,
                ObjectType = "YeuCauThue",
                ObjectId = request.Id.ToString(),
                Action = "DAT_XE_HO_KHACH",
                NewValue = $"khach={customer.Id}; xe={vehicleId}; nhan={startAt:yyyy-MM-dd HH:mm}; tra={endAt:yyyy-MM-dd HH:mm}",
                At = VietnamTime.Now
            });
            await db.SaveChangesAsync(ct);
            await tx.CommitAsync(ct);

            request.Customer = customer;
            return request;
        }
        catch (DomainException ex) when (IsScheduleConflict(ex))
        {
                                                                                             
                                                                                                 
            throw new DomainException("Xe vừa được giữ chỗ trong khoảng thời gian này, vui lòng chọn lại (BR-01).", 409);
        }
    }

    ///          
                                                                                                      
                                                                                                                  
                  
    public async Task<RentalRequest> CancelRequestAsync(int requestId, int actorId, bool isStaff, string? reason,
        CancellationToken ct = default)
    {
        var request = await db.RentalRequests.FirstOrDefaultAsync(r => r.Id == requestId, ct);
                                                                                                           
        if (request is null || (!isStaff && request.CustomerId != actorId))
            throw new DomainException("Không tìm thấy yêu cầu thuê.", 404);

        if (request.Status != RentalRequestStatus.Pending)
            throw new DomainException(request.Status == RentalRequestStatus.ConvertedToContract
                ? "Yêu cầu đã được lập hợp đồng. Hãy hủy ở hợp đồng tương ứng (FR-3.6)."
                : "Yêu cầu này đã được hủy trước đó.", 409);

        var text = (reason ?? "").Trim();
        if (isStaff && text.Length == 0)
            throw new DomainException("Vui lòng nhập lý do hủy yêu cầu.");
        if (text.Length > 200) text = text[..200];

        request.Status = RentalRequestStatus.Cancelled;
        db.AuditLogs.Add(new AuditLog
        {
            ActorId = actorId,
            ObjectType = "YeuCauThue",
            ObjectId = request.Id.ToString(),
            Action = "HUY_YEU_CAU",
            OldValue = "trangThai=1",
            NewValue = $"trangThai=3; boi={(isStaff ? "nhanVien" : "khach")}; lyDo={(text.Length == 0 ? "khong" : text)}",
            At = VietnamTime.Now
        });

        try
        {
            await db.SaveChangesAsync(ct);
        }
        catch (DomainException ex) when (ex.StatusCode == 409 && ex.Message.Contains("BR-08", StringComparison.Ordinal))
        {
                                                                                                    
            throw new DomainException("Yêu cầu vừa được xử lý ở nơi khác. Vui lòng tải lại trang.", 409);
        }
        return request;
    }

    ///                                                                                                                      
    public async Task<RentalContract> CreateContractFromRequestAsync(int requestId, int staffId, string? promotionCode = null, CancellationToken ct = default)
    {
        var now = VietnamTime.Now;
        var request = await db.RentalRequests
            .Include(r => r.Lines).ThenInclude(l => l.Vehicle).ThenInclude(v => v.VehicleType)
            .FirstOrDefaultAsync(r => r.Id == requestId, ct)
            ?? throw new DomainException("Không tìm thấy yêu cầu thuê.", 404);

        if (request.Status != RentalRequestStatus.Pending)
            throw new DomainException("Yêu cầu không còn ở trạng thái Chờ xử lý.", 409);

        if (request.HoldUntil <= now)
        {
                                                                                                         
            request.Status = RentalRequestStatus.Cancelled;
            db.AuditLogs.Add(new AuditLog
            {
                ActorId = staffId,
                ObjectType = "YeuCauThue",
                ObjectId = request.Id.ToString(),
                Action = "TU_HUY_QUA_HAN",
                OldValue = "trangThai=1",
                NewValue = "trangThai=3; lyDo=het han giu cho (BR-15)",
                At = now
            });
            await db.SaveChangesAsync(ct);
            throw new DomainException("Yêu cầu quá 24 giờ chưa xử lý nên đã bị hủy và giải phóng lịch xe (BR-15).", 409);
        }

        if (request.Lines.Count == 0) throw new DomainException("Yêu cầu không có xe.", 409);
        var lines = new List<ContractLine>();
        foreach (var requested in request.Lines)
        {
            var vehicle = requested.Vehicle;
            if (requested.WithDriver && vehicle.Seats <= 2) throw new DomainException("Xe 2 chỗ không hỗ trợ tài xế.");
            var factor = await GetPriceFactorAsync(vehicle.VehicleTypeId, request.StartAt, ct);
            var quote = PricingCalculator.Quote(request.StartAt, request.EndAt, vehicle.DailyRate, vehicle.WeeklyRate, factor);
            lines.Add(new ContractLine
            {
                VehicleId = vehicle.Id, DailyRateAtBooking = quote.DailyRate, WeeklyRateAtBooking = quote.WeeklyRate,
                DayCount = quote.DayCount, WeekCount = quote.WeekCount,
                WithDriver = requested.WithDriver, DriverDailyFee = requested.WithDriver ? requested.DriverDailyFee : 0m
            });
        }
        var gross = lines.Sum(l => l.GrossLine);
        var driver = lines.Sum(l => l.DayCount * l.DriverDailyFee);

        Promotion? promotion = null;
        if (!string.IsNullOrWhiteSpace(promotionCode))
        {
            var code = promotionCode.Trim().ToUpperInvariant();
            promotion = await db.Promotions.AsNoTracking().FirstOrDefaultAsync(p =>
                p.Code == code && p.IsActive && p.StartAt <= now && now < p.EndAt, ct);
            if (promotion is null)
                throw new DomainException("Mã ưu đãi không hợp lệ, đã hết hạn hoặc chưa được kích hoạt.");
        }
        var bulkPercent = lines.Count >= 10 ? 10m : lines.Count >= 6 ? 6m : 0m;
        var percent = Math.Max(promotion?.DiscountPercent ?? 0m, bulkPercent);
        var usePromotion = promotion is not null && promotion.DiscountPercent >= bulkPercent;
        var discount = decimal.Round(gross * percent / 100m, 0, MidpointRounding.AwayFromZero);

        await using var tx = await db.BeginTransactionAsync(ct);

        request.Status = RentalRequestStatus.ConvertedToContract;
        var contract = new RentalContract
        {
            Code = NewCode("HD", now),
            CreatedAt = now,
            StartAt = request.StartAt,
            EndAt = request.EndAt,
            GrossAmount = gross,
            DriverAmount = driver,
            VatRate = .08m,
            PromotionId = usePromotion ? promotion!.Id : null,
            PromotionName = usePromotion ? promotion!.Name : percent > 0 ? "Ưu đãi thuê nhiều xe" : null,
            PromotionPercent = percent > 0 ? percent : null,
            DiscountAmount = discount,
            DepositAmount = request.Lines.Sum(l => l.Vehicle.DepositAmount),
            Status = ContractStatus.PendingConfirmation,
            HoldUntil = now.AddHours(BookingRules.HoldHours),
            CustomerId = request.CustomerId,
            CreatedById = staffId,
            RentalRequestId = request.Id,
            PickupLocationId = request.PickupLocationId,
            ReturnLocationId = request.ReturnLocationId,
            Lines = lines
        };
        contract.History.Add(new ContractHistory
        {
            FromStatus = null,
            ToStatus = ContractStatus.PendingConfirmation,
            ChangedAt = now,
            ChangedById = staffId,
            Note = "Lập hợp đồng từ yêu cầu thuê"
        });
        db.Contracts.Add(contract);
        db.AuditLogs.Add(new AuditLog
        {
            ActorId = staffId,
            ObjectType = "HopDong",
            ObjectId = contract.Code,
            Action = "LAP_HOP_DONG",
            NewValue = $"trangThai=0; tongTienGoc={gross}; uuDai={promotion?.Code ?? "khong"}; giam={discount}; tongThanhToan={contract.TotalPayable}",
            At = now
        });

        await db.SaveChangesAsync(ct);
        await tx.CommitAsync(ct);
        return contract;
    }

    ///                                                                                
    public async Task<IReadOnlyList<ConfirmationCheck>> EvaluateChecksAsync(RentalContract contract, CancellationToken ct = default)
    {
        var now = VietnamTime.Now;
        var paid = await db.Payments.AsNoTracking()
            .Where(p => p.ContractId == contract.Id && p.Type == PaymentType.Deposit && p.StatusCode == 1)
            .SumAsync(p => p.Amount, ct);
        var clash = await HasScheduleClashAsync(contract, now, ct);
        return ConfirmationRules.Evaluate(contract, paid, clash);
    }

    ///                                                                                                               
    public async Task<RentalContract> ConfirmContractAsync(int contractId, int staffId, CancellationToken ct = default)
    {
        var now = VietnamTime.Now;
        var contract = await db.Contracts
            .Include(c => c.Customer).ThenInclude(u => u.DriverLicense)
            .Include(c => c.Lines).ThenInclude(l => l.Vehicle).ThenInclude(v => v.VehicleType)
            .FirstOrDefaultAsync(c => c.Id == contractId, ct)
            ?? throw new DomainException("Không tìm thấy hợp đồng.", 404);

        if (contract.Status != ContractStatus.PendingConfirmation)
            throw new DomainException("Hợp đồng không ở trạng thái Chờ xác nhận.", 409);
        if (contract.HoldUntil is { } hold && hold <= now)
            throw new DomainException("Hợp đồng quá 24 giờ chưa đặt cọc nên hết hạn giữ chỗ (BR-15).", 409);

        var checks = await EvaluateChecksAsync(contract, ct);
        if (!ConfirmationRules.CanConfirm(checks))
        {
            var failed = checks.Where(c => !c.Passed).Select(c => c.Label);
            throw new DomainException("Chưa đủ điều kiện xác nhận: " + string.Join("; ", failed), 409);
        }

        await using var tx = await db.BeginTransactionAsync(ct);
        contract.Status = ContractStatus.Confirmed;
        contract.History.Add(new ContractHistory
        {
            FromStatus = ContractStatus.PendingConfirmation,
            ToStatus = ContractStatus.Confirmed,
            ChangedAt = now,
            ChangedById = staffId,
            Note = "Xác nhận hợp đồng sau khi đủ cọc"
        });
        db.AuditLogs.Add(new AuditLog
        {
            ActorId = staffId,
            ObjectType = "HopDong",
            ObjectId = contract.Code,
            Action = "XAC_NHAN_HOP_DONG",
            OldValue = "trangThai=0",
            NewValue = "trangThai=1",
            At = now
        });

        await db.SaveChangesAsync(ct);
        await tx.CommitAsync(ct);
        return contract;
    }

    ///                                                                                                       
    public async Task<Payment> RecordPaymentAsync(int contractId, PaymentType type, decimal amount, string method,
        int actorId, CancellationToken ct = default)
    {
        if (type != PaymentType.Deposit)
            throw new DomainException("Thanh toán sau thuê được ghi nhận ở mục Bàn giao và nhận xe.");
        if (!PaymentMethods.IsAllowed(method))
            throw new DomainException("Hình thức thanh toán không hợp lệ.");
        if (amount <= 0)
            throw new FieldValidationException(new Dictionary<string, string> { ["Amount"] = "Số tiền phải lớn hơn 0 (BR-02)." });

        var contract = await db.Contracts.FirstOrDefaultAsync(c => c.Id == contractId, ct)
            ?? throw new DomainException("Không tìm thấy hợp đồng.", 404);

        if (contract.Status is ContractStatus.Cancelled or ContractStatus.Completed)
            throw new DomainException("Hợp đồng đã đóng, không ghi nhận thêm giao dịch (BR-04).", 409);
        if (type == PaymentType.Deposit && contract.Status != ContractStatus.PendingConfirmation)
            throw new DomainException("Chỉ ghi nhận đặt cọc khi hợp đồng đang Chờ xác nhận (FR-3.3b).", 409);
        if (type == PaymentType.Deposit && contract.HoldUntil is { } holdUntil && holdUntil <= VietnamTime.Now)
            throw new DomainException(HoldExpiredMessage, 409);

        var now = VietnamTime.Now;
        await using var tx = await db.BeginTransactionAsync(ct);
        if (type == PaymentType.Deposit)
        {
                                                                                                                    
                                                                                                                           
                                                                                                                               
            var locked = await db.ExecuteSqlAsync(
                $"UPDATE dbo.hopDong SET trangThai = trangThai WHERE idHopDong = {contractId} AND trangThai = 0 AND hanGiuCho > DATEADD(HOUR,7,SYSUTCDATETIME())",
                ct);
            if (locked == 0) throw new DomainException(HoldExpiredMessage, 409);
        }

        var payment = new Payment
        {
            Code = NewCode("GD", now),
            ContractId = contractId,
            Amount = amount,
            Type = type,
            Method = method,
            PaidAt = now,
            StatusCode = 1,
            ActorId = actorId
        };
        db.Payments.Add(payment);
        db.AuditLogs.Add(new AuditLog
        {
            ActorId = actorId,
            ObjectType = "ThanhToan",
            ObjectId = payment.Code,
            Action = "GHI_NHAN_GIAO_DICH",
            NewValue = $"loai={(int)type}; soTien={amount}; hopDong={contract.Code}",
            At = now
        });

        await db.SaveChangesAsync(ct);
        await tx.CommitAsync(ct);
        return payment;
    }

    ///          
                                                                                                    
                                                                               
                                                                               
                  
    public async Task<RentalContract> CancelContractAsync(int contractId, int staffId, CancellationKind kind,
        string reason, CancellationToken ct = default)
    {
        var now = VietnamTime.Now;
        var contract = await db.Contracts
            .Include(c => c.Handover)
            .Include(c => c.History)
            .Include(c => c.Payments)
            .FirstOrDefaultAsync(c => c.Id == contractId, ct)
            ?? throw new DomainException("Không tìm thấy hợp đồng.", 404);

        if (contract.Status != ContractStatus.Confirmed || contract.Handover is not null)
            throw new DomainException("Chỉ hủy hợp đồng đã xác nhận và chưa bàn giao xe (FR-3.6).", 409);
        if (kind == CancellationKind.NoShow && now < contract.StartAt.AddHours(BookingRules.NoShowHours))
            throw new DomainException($"Chỉ ghi nhận khách không đến sau {BookingRules.NoShowHours} giờ kể từ giờ nhận xe (UC-03 A4).", 409);
        if (string.IsNullOrWhiteSpace(reason))
            throw new DomainException("Vui lòng nhập lý do hủy.");

        var settlement = PricingCalculator.SettleDeposit(kind, now, contract.StartAt, contract.DepositAmount);
        var trimmed = reason.Trim();
        var shortReason = trimmed.Length > 255 ? trimmed[..255] : trimmed;

        await using var tx = await db.BeginTransactionAsync(ct);

        contract.Status = ContractStatus.Cancelled;
        contract.CancelReason = shortReason;
        contract.History.Add(new ContractHistory
        {
            FromStatus = ContractStatus.Confirmed,
            ToStatus = ContractStatus.Cancelled,
            ChangedAt = now,
            ChangedById = staffId,
            Note = shortReason.Length > 200 ? shortReason[..200] : shortReason
        });
        if (settlement.Retained > 0)
        {
                                                                                              
            contract.Payments.Add(new Payment
            {
                Code = NewCode("GD", now),
                Amount = settlement.Retained,
                Type = PaymentType.Forfeit,
                Method = null,
                PaidAt = now,
                StatusCode = 1,
                ActorId = staffId
            });
        }
        db.AuditLogs.Add(new AuditLog
        {
            ActorId = staffId,
            ObjectType = "HopDong",
            ObjectId = contract.Code,
            Action = "HUY_HOP_DONG",
            OldValue = "trangThai=1",
            NewValue = $"trangThai=4; loai={kind}; hoanCoc={settlement.Refund}; giuCoc={settlement.Retained}",
            At = now
        });

        await db.SaveChangesAsync(ct);
        await tx.CommitAsync(ct);
        return contract;
    }

    public Task<List<RentalRequest>> GetRequestsForStaffAsync(CancellationToken ct = default) =>
        db.RentalRequests.AsNoTracking()
            .Include(r => r.Customer).Include(r => r.Lines).ThenInclude(l => l.Vehicle)
            .OrderByDescending(r => r.CreatedAt).Take(100)
            .ToListAsync(ct);

    public Task<List<RentalContract>> GetContractsForStaffAsync(CancellationToken ct = default) =>
        db.Contracts.AsNoTracking()
            .Include(c => c.Customer)
            .Include(c => c.Lines).ThenInclude(l => l.Vehicle)
            .OrderByDescending(c => c.CreatedAt).Take(100)
            .ToListAsync(ct);

    public Task<List<RentalRequest>> GetRequestsForCustomerAsync(int customerId, CancellationToken ct = default) =>
        db.RentalRequests.AsNoTracking()
            .Include(r => r.Lines).ThenInclude(l => l.Vehicle)
            .Where(r => r.CustomerId == customerId)
            .OrderByDescending(r => r.CreatedAt)
            .ToListAsync(ct);

    public Task<List<RentalContract>> GetContractsForCustomerAsync(int customerId, CancellationToken ct = default) =>
        db.Contracts.AsNoTracking()
            .Include(c => c.Lines).ThenInclude(l => l.Vehicle)
            .Where(c => c.CustomerId == customerId)
            .OrderByDescending(c => c.CreatedAt)
            .ToListAsync(ct);

    ///          
                                                                                                             
                  
    public async Task<RentalContract?> GetContractAsync(int id, int? customerId, CancellationToken ct = default)
    {
        IQueryable<RentalContract> query = db.Contracts.AsNoTracking()
            .Include(c => c.Customer).ThenInclude(u => u.DriverLicense)
            .Include(c => c.Lines).ThenInclude(l => l.Vehicle).ThenInclude(v => v.VehicleType)
            .Include(c => c.PickupLocation)
            .Include(c => c.ReturnLocation)
            .Include(c => c.History)
            .Include(c => c.Payments)
            .Include(c => c.Handover).ThenInclude(h => h.Images)
            .Where(c => c.Id == id);

        if (customerId is { } cid) query = query.Where(c => c.CustomerId == cid);
        return await query.FirstOrDefaultAsync(ct);
    }

    private async Task<bool> HasScheduleClashAsync(RentalContract contract, DateTime now, CancellationToken ct)
    {
        var vehicleIds = contract.Lines.Select(l => l.VehicleId).ToArray();
        var start = contract.StartAt;
        var end = contract.EndAt;

        var contractClash = await db.ContractLines.AsNoTracking().AnyAsync(l =>
            vehicleIds.Contains(l.VehicleId) && l.ContractId != contract.Id
            && (l.Contract.Status == ContractStatus.Confirmed
                || l.Contract.Status == ContractStatus.Active
                || l.Contract.Status == ContractStatus.Completed
                || (l.Contract.Status == ContractStatus.PendingConfirmation && l.Contract.HoldUntil > now))
            && l.Contract.StartAt.Date <= end.Date
            && ((l.Contract.Status == ContractStatus.Active && (l.Contract.Handover == null || l.Contract.Handover.ReturnedAt == null))
                || start.Date <= (l.Contract.Handover != null && l.Contract.Handover.ReturnedAt != null
                    && l.Contract.Handover.ReturnedAt.Value > l.Contract.EndAt
                    ? l.Contract.Handover.ReturnedAt.Value.Date : l.Contract.EndAt.Date)), ct);
        if (contractClash) return true;

        return await db.RentalRequests.AsNoTracking().AnyAsync(r =>
            r.Lines.Any(l => vehicleIds.Contains(l.VehicleId)) && r.Id != contract.RentalRequestId && r.Status == RentalRequestStatus.Pending && r.HoldUntil > now
            && r.StartAt.Date <= end.Date && start.Date <= r.EndAt.Date, ct);
    }

    private async Task<decimal> GetPriceFactorAsync(int vehicleTypeId, DateTime at, CancellationToken ct)
    {
        var factor = await db.PriceRules.AsNoTracking()
            .Where(r => r.VehicleTypeId == vehicleTypeId && r.IsActive && r.StartAt <= at && at < r.EndAt)
            .Select(r => (decimal?)r.Factor)
            .FirstOrDefaultAsync(ct);
        return factor ?? 1m;
    }

    ///          
                                                                                                                 
                                                                                                     
                  
    private async Task<User> FindCustomerForBookingAsync(string? customerKey, CancellationToken ct)
    {
        var key = (customerKey ?? "").Trim();
        if (key.Length == 0)
            throw new DomainException("Vui lòng nhập email hoặc số điện thoại của khách.");

        var query = db.Users
            .Include(u => u.Role)
            .Include(u => u.DriverLicense)
            .Where(u => u.Role.Code == RoleCodes.Customer);

        if (key.Contains('@'))
        {
            var email = key.ToLower();
            query = query.Where(u => u.Email.ToLower() == email);
        }
        else
        {
                                                                                                  
            var phone = new string(key.Where(char.IsDigit).ToArray());
            if (phone.Length < 10)
                throw new DomainException("Vui lòng nhập email hoặc số điện thoại hợp lệ của khách.");
            query = query.Where(u => u.Phone == phone);
        }

        var matches = await query.Take(2).ToListAsync(ct);

        if (matches.Count == 0)
            throw new DomainException("Không tìm thấy khách hàng này. Khách cần đăng ký tài khoản trước khi nhân viên đặt hộ (UC-02 A7).", 404);
        if (matches.Count > 1)
            throw new DomainException("Có nhiều tài khoản trùng số điện thoại này. Vui lòng nhập email của khách.");

        var customer = matches[0];
        if (!customer.IsActive)
            throw new DomainException("Tài khoản của khách đang bị khóa, không thể đặt xe hộ.", 403);

        var missing = new List<string>();
        if (string.IsNullOrWhiteSpace(customer.FullName)) missing.Add("họ tên");
        if (string.IsNullOrWhiteSpace(customer.Phone)) missing.Add("số điện thoại");
        if (string.IsNullOrWhiteSpace(customer.IdNumber)) missing.Add("giấy tờ tùy thân");
        if (customer.BirthDate is null) missing.Add("ngày sinh");
        if (customer.DriverLicense is null) missing.Add("GPLX");
        if (missing.Count > 0)
            throw new DomainException("Hồ sơ của khách còn thiếu: " + string.Join(", ", missing)
                                      + ". Khách cần bổ sung ở trang Hồ sơ và GPLX trước khi đặt hộ.");
        return customer;
    }

    ///                                                                                                           
    private static bool IsScheduleConflict(DomainException ex) =>
        ex.StatusCode == 409 && ex.Message.Contains("BR-01", StringComparison.Ordinal);

    ///                                                                                                                    
    private static string NewCode(string prefix, DateTime now) =>
        $"{prefix}{now:yyyyMMddHHmmss}{Guid.NewGuid().ToString("N")[..6].ToUpperInvariant()}";

    private const string HoldExpiredMessage =
        "Hợp đồng đã hết hạn giữ chỗ hoặc không còn ở trạng thái Chờ xác nhận, nên không nhận đặt cọc (BR-15).";

    ///          
                                                                                                            
                  
    public async Task<IReadOnlyList<DepositReceiptLine>> GetDepositReceiptsAsync(int contractId, CancellationToken ct = default)
    {
        var deposits = await db.Payments.AsNoTracking()
            .Where(p => p.ContractId == contractId && p.Type == PaymentType.Deposit && p.StatusCode == 1)
            .OrderBy(p => p.PaidAt)
            .ToListAsync(ct);

        var actorIds = deposits.Select(p => p.ActorId).Distinct().ToList();
        var names = await db.Users.AsNoTracking()
            .Where(u => actorIds.Contains(u.Id))
            .Select(u => new { u.Id, u.FullName })
            .ToDictionaryAsync(u => u.Id, u => u.FullName, ct);

        return deposits
            .Select(p => new DepositReceiptLine(p.Code, p.Amount, p.Method, p.PaidAt,
                names.TryGetValue(p.ActorId, out var name) ? name : "—"))
            .ToList();
    }
}

///                                                              
public sealed record DepositReceiptLine(string Code, decimal Amount, string? Method, DateTime PaidAt, string ActorName);

public sealed record RequestedVehicle(int VehicleId, bool WithDriver);
