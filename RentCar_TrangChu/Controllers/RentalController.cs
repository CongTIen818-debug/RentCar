                                                         
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using RentCar.Models;
using RentCar.Services;
using System.Security.Claims;
using RentCar.Data;
using Microsoft.Data.SqlClient;
using RentCar.Domain.Common;
                                            
using RentCar.Domain.Entities;
using RentCar.Domain.Enums;
using RentCar.Infrastructure.Persistence;
  
using RentCar.Application.Rentals;
namespace RentCar.Controllers;

[AutoValidateAntiforgeryToken]
[ResponseCache(NoStore = true, Location = ResponseCacheLocation.None)]
                                                
  
                              
                                                                                                  
                                                                                                                   
  
public class RentalController(
    VehicleCatalog catalog, RentalSelection selection, RentalPricing pricing, RentCarDbContext db,
    CustomerRequestSubmission submission, ILogger<RentalController> logger, CustomerRequests requests,
    AppDbContext managementDb, RentalService rentalService) : Controller
  
{

                                                                            
                                                                                            
                                                                                                    
    [HttpGet]
    public Task<IActionResult> Index(DateTime? pickupAt, DateTime? returnAt, int? pickupLocationId, CancellationToken cancellationToken) =>
        Build(null, null, pickupAt, returnAt, pickupLocationId, cancellationToken);

    [HttpPost]
    public async Task<IActionResult> Add(int id, bool withDriver, string? intent,
        DateTime? pickupAt, DateTime? returnAt, int? pickupLocationId, CancellationToken cancellationToken)
    {
        if (!ModelState.IsValid) return BadRequest();
                                                                               
                                                                                                         
                                                                                           
        var car = await catalog.Query().SingleOrDefaultAsync(car => car.Id == id, cancellationToken);
        if (car is null) return NotFound();
        if (withDriver && catalog.Seats(car) <= 2)
            return BadRequest("Xe này không hỗ trợ thuê kèm tài xế.");
        if (pickupLocationId.HasValue)
        {
            if (!(await catalog.LocationsAsync(cancellationToken)).Any(l => l.Id == pickupLocationId)) return BadRequest("Điểm giao nhận không hợp lệ.");
            selection.SetLocation(pickupLocationId.Value);
        }
                                                                                         
                                                                                            
        selection.Add(id, withDriver);
                                                                                          
                                                                                                
        if (intent == "review")
            return RedirectToAction(nameof(Index), new { pickupAt, returnAt });
        if(Request.Headers.Accept.ToString().Contains("application/json",StringComparison.OrdinalIgnoreCase))
            return Json(new{count=selection.Read().Count,message="Đã thêm xe và lựa chọn tài xế vào đội xe."});
        TempData["CustomerMessage"] = "Đã thêm xe và lựa chọn tài xế vào đội xe.";
                                                                      
        TempData["ShowContinueShopping"] = true;
          
        return RedirectToAction("Details", "Cars", new { id, pickupAt, returnAt, withDriver, pickupLocationId });
    }

    [HttpPost]
    public async Task<IActionResult> UpdateDriver(int id, bool withDriver, DateTime? pickupAt,
        DateTime? returnAt, CancellationToken cancellationToken)
    {
        if (!ModelState.IsValid) return BadRequest();
        if (!selection.Read().Contains(id)) return NotFound();
        var car = await catalog.Query(false).SingleOrDefaultAsync(car => car.Id == id, cancellationToken);
        if (car is null) return NotFound();
        if (withDriver && catalog.Seats(car) <= 2)
            return BadRequest("Xe này không hỗ trợ thuê kèm tài xế.");
        selection.SetDriver(id, withDriver);
        return RedirectToAction(nameof(Index), new { pickupAt, returnAt });
    }

    [HttpPost]
    public IActionResult Remove(int id, DateTime? pickupAt, DateTime? returnAt)
    {
        selection.Remove(id);
        return RedirectToAction(nameof(Index), new { pickupAt, returnAt });
    }

    [HttpGet]
    public Task<IActionResult> Review(int? id, bool? withDriver, DateTime? pickupAt, DateTime? returnAt,
        int? pickupLocationId, CancellationToken cancellationToken) => Build(id, withDriver, pickupAt, returnAt, pickupLocationId, cancellationToken);

                                                                                                  
                                                                                                  
                                                                                                     
    private async Task<IActionResult> Build(int? id, bool? withDriver, DateTime? pickupAt, DateTime? returnAt,
        int? pickupLocationId, CancellationToken cancellationToken)
    {
                                                                                                
                                                                                                     
        var ids = id.HasValue ? new List<int> { id.Value } : selection.Read();
        var cars = await catalog.Query(false, pickupAt.HasValue ? pickupAt.Value : null).Where(car => ids.Contains(car.Id))
            .OrderBy(car => car.Id).ToListAsync(cancellationToken);
        if (id.HasValue && cars.Count == 0) return NotFound();
        var driverIds = selection.DriverIds();
        if (id.HasValue && withDriver.HasValue)
        {
            if (withDriver.Value) driverIds.Add(id.Value); else driverIds.Remove(id.Value);
        }
                                                                                                                
                                                                                                            
        var lines = cars.Select(car => new RentalLine(car, catalog.Seats(car) > 2,
            catalog.Seats(car) > 2 && driverIds.Contains(car.Id))).ToList();
        var error = cars.Count != ids.Count ? "Có xe không còn trong danh sách. Vui lòng chọn lại." :
            cars.Any(car => !car.IsReady) ? "Có xe hiện không sẵn sàng. Vui lòng bỏ xe đó khỏi danh sách." : null;
        var days = 0;
        if (pickupAt.HasValue || returnAt.HasValue ||
            Request.Query.ContainsKey(nameof(pickupAt)) || Request.Query.ContainsKey(nameof(returnAt)))
        {
            var zone = TimeZoneInfo.FindSystemTimeZoneById("SE Asia Standard Time");
            var today = TimeZoneInfo.ConvertTimeFromUtc(DateTime.UtcNow, zone).Date;
            if (!ModelState.IsValid || pickupAt is null || returnAt is null)
                error = "Vui lòng nhập đầy đủ ngày giờ nhận và trả hợp lệ.";
            else if (pickupAt.Value.Date <= today)
                error = "Ngày nhận xe phải sau ngày hôm nay.";
            else if (returnAt <= pickupAt)
                error = "Ngày giờ trả phải sau ngày giờ nhận.";
            else if ((returnAt.Value - pickupAt.Value).TotalHours < 4 || (returnAt.Value - pickupAt.Value).TotalDays > 30)
                error = "Thời gian thuê cần từ 4 giờ đến 30 ngày.";
            else if (error is null && cars.Count > 0)
            {
                var start = DateTime.SpecifyKind(pickupAt.Value, DateTimeKind.Unspecified);
                var end = DateTime.SpecifyKind(returnAt.Value, DateTimeKind.Unspecified);
                var available = await catalog.AvailableAsync(catalog.Query(), start, end, cancellationToken);
                if (await available.CountAsync(car => ids.Contains(car.Id), cancellationToken) != cars.Count)
                    error = "Có xe không còn trống trong thời gian này. Vui lòng đổi lịch hoặc chọn xe khác.";
                                                                                         
                                                                                                       
                else days = (int)Math.Ceiling((returnAt.Value - pickupAt.Value).TotalDays);
            }
        }
                                                                                     
                                                                                                           
                                                                                              
        var price = await pricing.QuoteAsync(cars, lines.Count(line => line.WithDriver), Math.Max(1, days), pickupAt.HasValue?pickupAt.Value:VietnamTime.Now, cancellationToken);
        var locations = await catalog.LocationsAsync(cancellationToken);
        var selectedLocation = pickupLocationId ?? selection.LocationId();
        if (!locations.Any(l => l.Id == selectedLocation)) selectedLocation = null;
        if (selectedLocation.HasValue) selection.SetLocation(selectedLocation.Value);
        return View("Index", new RentalReviewViewModel(lines, pickupAt, returnAt, days, price, error, id)
        { Locations = locations, PickupLocationId = selectedLocation });
    }
         
                                                                                      
      
             
                                                                                                             
                                                               
     
           
     

              
                                                                                                              
                                                                                 
     
           
     
      
    [HttpGet]
    public async Task<IActionResult> Checkout(int? requestId = null, int? contractId = null, CancellationToken cancellationToken = default)
    {
        if (User.Identity?.IsAuthenticated == true && !User.IsInRole("KHACHHANG"))
            return Forbid();

        if (User.Identity?.IsAuthenticated != true ||
            !int.TryParse(User.FindFirstValue(ClaimTypes.NameIdentifier), out var customerId))
        {
            var returnUrl = Url.Action(nameof(Checkout), "Rental", new { requestId, contractId });
            ViewBag.LoginUrl = Url.Action("Login", "Account", new { returnUrl })!;
            TempData["CustomerMessage"] = "Vui lòng đăng nhập để thanh toán đặt cọc.";
            return View("RequireLogin");
        }

        var contract = await LoadCustomerContractAsync(customerId, requestId, contractId, cancellationToken);
        if (contract is null)
        {
            TempData["RequestError"] = "Không tìm thấy hợp đồng chờ đặt cọc tương ứng. Vui lòng chọn từ yêu cầu đã duyệt.";
            return RedirectToAction("Index", "MyRequests");
        }

        var depositPaid = contract.Payments
            .Where(p => p.Type == PaymentType.Deposit && p.StatusCode == 1)
            .Sum(p => p.Amount);

        if (contract.Status != ContractStatus.PendingConfirmation)
        {
            TempData["CustomerMessage"] = $"Hợp đồng {contract.Code} không còn ở trạng thái chờ đặt cọc.";
            return RedirectToAction("Details", "MyContracts", new { id = contract.Id });
        }

        if (depositPaid >= contract.DepositAmount)
        {
            TempData["CustomerMessage"] = $"Hợp đồng {contract.Code} đã ghi nhận đủ tiền đặt cọc.";
            return RedirectToAction("Details", "MyContracts", new { id = contract.Id });
        }

        if (contract.HoldUntil is { } holdUntil && holdUntil <= VietnamTime.Now)
        {
            TempData["RequestError"] = "Đã quá thời hạn thanh toán cọc 24 tiếng, vui lòng gửi lại yêu cầu.";
            return RedirectToAction("Index", "MyRequests");
        }

        return View(BuildCheckoutViewModel(contract, depositPaid, "Chuyển khoản", null));
    }

    [HttpPost]
    public async Task<IActionResult> Checkout(int contractId, int? requestId, string? paymentMethod, CancellationToken cancellationToken = default)
    {
        if (User.Identity?.IsAuthenticated == true && !User.IsInRole("KHACHHANG"))
            return Forbid();

        if (User.Identity?.IsAuthenticated != true ||
            !int.TryParse(User.FindFirstValue(ClaimTypes.NameIdentifier), out var customerId))
        {
            return RedirectToAction("Login", "Account");
        }

        var contract = await LoadCustomerContractAsync(customerId, requestId, contractId, cancellationToken);
        if (contract is null)
            return NotFound();

        var depositPaid = contract.Payments
            .Where(p => p.Type == PaymentType.Deposit && p.StatusCode == 1)
            .Sum(p => p.Amount);
        var depositRemaining = Math.Max(0m, contract.DepositAmount - depositPaid);

        if (depositRemaining <= 0m)
        {
            TempData["CustomerMessage"] = $"Hợp đồng {contract.Code} đã ghi nhận đủ tiền đặt cọc.";
            return RedirectToAction("Details", "MyContracts", new { id = contract.Id });
        }

        var method = paymentMethod?.Trim();
        if (method is not ("Chuyển khoản" or "Cổng thử nghiệm"))
        {
            return View(BuildCheckoutViewModel(contract, depositPaid, "Chuyển khoản", "Vui lòng chọn phương thức thanh toán hợp lệ."));
        }

        try
        {
            var payment = await rentalService.RecordPaymentAsync(
                contract.Id,
                PaymentType.Deposit,
                depositRemaining,
                method,
                customerId,
                cancellationToken);

            TempData["CustomerMessage"] = $"Thanh toán đặt cọc thành công ({payment.Code} · {depositRemaining:N0} ₫).";
            return RedirectToAction("Details", "MyContracts", new { id = contract.Id });
        }
        catch (DomainException ex)
        {
            return View(BuildCheckoutViewModel(contract, depositPaid, method, ex.Message));
        }
        catch (FieldValidationException ex)
        {
            return View(BuildCheckoutViewModel(contract, depositPaid, method, string.Join(" ", ex.Errors.Values)));
        }
    }

    private async Task<RentalContract?> LoadCustomerContractAsync(int customerId, int? requestId, int? contractId, CancellationToken ct)
    {
        if (!contractId.HasValue && !requestId.HasValue)
            return null;

        var query = managementDb.Contracts
            .AsNoTracking()
            .Include(c => c.Customer)
            .Include(c => c.PickupLocation)
            .Include(c => c.ReturnLocation)
            .Include(c => c.Lines).ThenInclude(l => l.Vehicle)
            .Include(c => c.Payments)
            .AsSplitQuery()
            .Where(c => c.CustomerId == customerId);

        return contractId.HasValue
            ? await query.FirstOrDefaultAsync(c => c.Id == contractId.Value, ct)
            : await query.FirstOrDefaultAsync(c => c.RentalRequestId == requestId!.Value, ct);
    }

    private static CheckoutViewModel BuildCheckoutViewModel(RentalContract c, decimal depositPaid, string selectedMethod, string? error) =>
        new()
        {
            RequestId = c.RentalRequestId,
            ContractId = c.Id,
            ContractCode = c.Code,
            StartAt = c.StartAt,
            EndAt = c.EndAt,
            HoldUntil = c.HoldUntil,
            PickupLocationName = c.PickupLocation.Name,
            PickupLocationAddress = c.PickupLocation.Address,
            ReturnLocationName = c.ReturnLocation.Name,
            ReturnLocationAddress = c.ReturnLocation.Address,
            CustomerName = c.Customer.FullName,
            CustomerEmail = c.Customer.Email,
            CustomerPhone = c.Customer.Phone,
            CustomerAddress = c.Customer.Address,
            Lines = c.Lines.OrderBy(l => l.Id).Select(l => new CheckoutVehicleLine(
                l.VehicleId,
                l.Vehicle.Name,
                l.Vehicle.PlateNumber,
                l.Vehicle.PrimaryImagePath,
                l.DayCount,
                l.WeekCount,
                l.DailyRateAtBooking,
                l.WeeklyRateAtBooking,
                l.GrossLine,
                l.WithDriver,
                l.DriverDailyFee)).ToList(),
            GrossAmount = c.GrossAmount,
            DiscountAmount = c.DiscountAmount,
            PromotionName = c.PromotionName,
            DriverAmount = c.DriverAmount,
            VatRate = c.VatRate,
            VatAmount = c.VatAmount,
            TotalPayable = c.TotalPayable,
            DepositRequired = c.DepositAmount,
            DepositPaid = depositPaid,
            SelectedMethod = selectedMethod,
            ErrorMessage = error
        };
      
         
                                                                                                       
    [HttpPost]
    public Task<IActionResult> CreateRequest(int id, DateTime? pickupAt, DateTime? returnAt,
        int? pickupLocationId, bool withDriver, CancellationToken cancellationToken) =>
        SendRequest([new RequestedVehicle(id, withDriver)], false, id, pickupAt, returnAt, pickupLocationId, cancellationToken);

    [HttpPost]
    public Task<IActionResult> CreateListRequest(int[]? carIds, DateTime? pickupAt, DateTime? returnAt,
        int? pickupLocationId, CancellationToken cancellationToken)
    {
        var ids = carIds is { Length: > 0 } ? carIds : selection.Read().ToArray();
        var drivers = selection.DriverIds();
        return SendRequest(ids.Select(id => new RequestedVehicle(id, drivers.Contains(id))).ToArray(),
            true, null, pickupAt, returnAt, pickupLocationId, cancellationToken);
    }
                                                                                                              
                                                                               
                                                                                                      
    private async Task<IActionResult> SendRequest(IReadOnlyList<RequestedVehicle> vehicles, bool isList, int? id,
        DateTime? pickupAt, DateTime? returnAt, int? pickupLocationId, CancellationToken ct)
    {
                                                                                           
                                                                                                
        var locationId = pickupLocationId ?? selection.LocationId();
        var route = new { id, pickupAt=pickupAt?.ToString("s"), returnAt=returnAt?.ToString("s"), pickupLocationId=locationId, withDriver=vehicles.FirstOrDefault()?.WithDriver };
        var returnUrl = isList ? Url.Action(nameof(Index), "Rental", route) : Url.Action("Details", "Cars", route);
        if (User.Identity?.IsAuthenticated != true || !int.TryParse(User.FindFirstValue(ClaimTypes.NameIdentifier), out var customerId))
            return RedirectToAction("Login", "Account", new { returnUrl });
        if (!User.IsInRole("KHACHHANG")) return Forbid();
        try
        {
            if (!ModelState.IsValid || pickupAt is null || returnAt is null || locationId is null)
                throw new DomainException("Vui lòng nhập đầy đủ ngày giờ nhận, trả và chọn điểm giao nhận hợp lệ.");
                                                                                  
                                                                                               
                                                                                                           
            var requestId = await submission.SubmitAsync(customerId, vehicles, pickupAt.Value, returnAt.Value, locationId.Value, ct);
            selection.SetLocation(locationId.Value);
                                                                             
                                                                                     
            if (isList) foreach (var vehicle in vehicles) selection.Remove(vehicle.VehicleId);
            TempData["CustomerMessage"] = $"Đã gửi yêu cầu #{requestId} ({vehicles.Count} xe). Yêu cầu được giữ chỗ 24 giờ kể từ lúc gửi.";
            return Redirect(Url.Action("Index", "MyRequests") + "#yeu-cau-" + requestId);
        }
        catch (DomainException ex) { TempData["RequestError"] = ex.Message; }
        catch (SqlException ex)
        {
            logger.LogWarning(ex, "Unable to submit customer rental request.");
            TempData["RequestError"] = "Không thể gửi yêu cầu lúc này. Xe có thể vừa được giữ chỗ; vui lòng kiểm tra lịch và thử lại.";
        }
        return LocalRedirect(returnUrl!);
    }

}
