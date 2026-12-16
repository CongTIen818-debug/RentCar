using System.Security.Claims;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using RentCar.Data;
using RentCar.Models;
using RentCar.Services;
using RentCar.Domain.Common;

namespace RentCar.Controllers;

[ResponseCache(NoStore = true, Location = ResponseCacheLocation.None)]
public class CarsController(VehicleCatalog catalog, RentCarDbContext database, RentalSelection selection, RentalPricing pricing) : Controller
{
    public async Task<IActionResult> Details(int id, DateTime? pickupAt, DateTime? returnAt, bool? withDriver,
        int? pickupLocationId, CancellationToken cancellationToken)
    {
        var car = await catalog.Query(false, pickupAt.HasValue ? pickupAt.Value : null).SingleOrDefaultAsync(car => car.Id == id, cancellationToken);
        if (car is null)
            return NotFound();

                                                                                 
                                                                                      
        var photos = await database.Database.SqlQuery<VehiclePhoto>($"""
            SELECT duongDanAnh AS ImageUrl FROM dbo.hinhAnhXe
            WHERE idXe = {id} AND NULLIF(duongDanAnh, '') IS NOT NULL
            """).ToListAsync(cancellationToken);
                                                                                                       
                                                                                                                 
        var images = photos.Select(photo => photo.ImageUrl).Prepend(car.ImageUrl ?? "")
            .Where(url => !string.IsNullOrWhiteSpace(url)).Distinct().ToList();
        var locations = await catalog.LocationsAsync(cancellationToken);
        var selectedLocation = pickupLocationId ?? selection.LocationId();
        if (!locations.Any(l => l.Id == selectedLocation)) selectedLocation = null;
                                                                                                    
                                                                                                     
        return View(new VehicleDetailsViewModel(car, images, catalog.Profile(car), pickupAt, returnAt,
            catalog.Seats(car) > 2 && (withDriver ?? selection.DriverIds().Contains(id)), catalog.Seats(car) > 2) { Locations = locations, PickupLocationId = selectedLocation });
    }
                                                                                                      
    [HttpGet]
                                                                                                       
                                                                                                      
    public async Task<IActionResult> Quote(int id, DateTime? pickupAt, DateTime? returnAt, bool withDriver,
        CancellationToken cancellationToken)
    {
        try
        {
            if (!ModelState.IsValid || pickupAt is null || returnAt is null)
                throw new DomainException("Vui lòng nhập đầy đủ ngày giờ nhận và trả hợp lệ.");
            CustomerRequestSubmission.ValidateSchedule(pickupAt.Value, returnAt.Value, VietnamTime.Now);
            var car = await catalog.Query(atVietnam: pickupAt.Value).SingleOrDefaultAsync(c => c.Id == id, cancellationToken)
                ?? throw new DomainException("Xe không tồn tại hoặc hiện không sẵn sàng.", 409);
            if (withDriver && car.Seats <= 2)
                throw new DomainException("Xe từ 2 chỗ trở xuống chỉ hỗ trợ tự lái.");
            var available = await catalog.AvailableAsync(catalog.Query(), pickupAt.Value, returnAt.Value, cancellationToken);
            if (!await available.AnyAsync(c => c.Id == id, cancellationToken))
                return StatusCode(409, new
                {
                    message = "Khoảng thời gian bạn chọn bị trùng với lịch đã đặt trước. Vui lòng chọn lịch khác.",
                    conflict = true
                });
            var days = (int)Math.Ceiling((returnAt.Value - pickupAt.Value).TotalDays);
                                                                        
                                                                                                          
                                                                                                                      
            var quote = await pricing.QuoteAsync([car], withDriver ? 1 : 0, days, pickupAt.Value, cancellationToken);
            return Json(new { days, weeks = car.WeeklyRate > 0 ? days / 7 : 0,
                extraDays = car.WeeklyRate > 0 && days >= 7 ? days % 7 : days,
                dailyRate = car.DailyRate, weeklyRate = car.WeeklyRate,
                driverDailyRate = withDriver ? RentalPricing.DriverDailyRate : 0,
                dailyTotal = car.DailyRate + (withDriver ? RentalPricing.DriverDailyRate : 0), total = quote.Payable, taxIncluded = true });
        }
        catch (DomainException error) { return StatusCode(error.StatusCode, new { message = error.Message }); }
    }

    [HttpGet]
    public async Task<IActionResult> BusyDates(int id, CancellationToken cancellationToken)
    {
        var now = VietnamTime.Now;
        var maxDate = now.Date.AddDays(365);

        string ToEndDate(DateTime start, DateTime end)
        {
            var capped = end > maxDate ? maxDate : end;
            var lastDay = capped.TimeOfDay == TimeSpan.Zero && capped.Date > start.Date
                ? capped.Date.AddDays(-1)
                : capped.Date;
            return lastDay.ToString("yyyy-MM-dd");
        }

        var selfBookings = await GetUserVehicleBookingsAsync(id, cancellationToken);
        var selfRanges = selfBookings.Select(b => new
        {
            start = b.StartAt.Date.ToString("yyyy-MM-dd"),
            end = ToEndDate(b.StartAt, b.EndAt)
        }).ToList();

        var allBusy = await database.Database.SqlQuery<VehicleBusyRange>($"""
            SELECT batDau AS StartAt, ketThuc AS EndAt
            FROM dbo.vLichXe
            WHERE idXe = {id} AND ketThuc > {now}
            """).ToListAsync(cancellationToken);

        var otherRanges = allBusy.Select(b => new
        {
            start = b.StartAt.Date.ToString("yyyy-MM-dd"),
            end = ToEndDate(b.StartAt, b.EndAt)
        }).ToList();

        return Json(new { selfRanges, otherRanges });
    }

    private async Task<IReadOnlyList<UserVehicleBooking>> GetUserVehicleBookingsAsync(int vehicleId, CancellationToken cancellationToken)
    {
        if (User.Identity?.IsAuthenticated != true ||
            !int.TryParse(User.FindFirstValue(ClaimTypes.NameIdentifier), out var customerId))
            return [];

        var now = VietnamTime.Now;
        return await database.Database.SqlQuery<UserVehicleBooking>($"""
            SELECT 'contract' AS Kind, h.idHopDong AS RecordId, ISNULL(h.maHopDong, '') AS Code,
                   h.ngayBatDauThue AS StartAt, h.ngayKetThucThue AS EndAt, h.trangThai AS Status
            FROM dbo.hopDong h
            INNER JOIN dbo.chiTietHopDong c ON c.idHopDong = h.idHopDong
            WHERE h.idNguoiDung = {customerId}
              AND c.idXe = {vehicleId}
              AND ((h.trangThai = 0 AND h.hanGiuCho > {now} AND h.ngayKetThucThue > {now})
                   OR (h.trangThai = 1 AND h.ngayKetThucThue > {now})
                   OR h.trangThai = 2)
            UNION ALL
            SELECT 'request' AS Kind, y.idYeuCau AS RecordId, '' AS Code,
                   y.ngayNhan AS StartAt, y.ngayTra AS EndAt, y.trangThai AS Status
            FROM dbo.yeuCauThue y
            INNER JOIN dbo.chiTietYeuCauThue cy ON cy.idYeuCau = y.idYeuCau
            WHERE y.idNguoiDung = {customerId}
              AND cy.idXe = {vehicleId}
              AND y.trangThai = 1
              AND y.hanGiuCho > {now}
              AND y.ngayTra > {now}
            ORDER BY Kind ASC, StartAt ASC
            """).ToListAsync(cancellationToken);
    }

}

