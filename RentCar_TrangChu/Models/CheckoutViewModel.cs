                                                      
namespace RentCar.Models;

public sealed record CheckoutVehicleLine(
    int VehicleId,
    string Name,
    string PlateNumber,
    string? ImageUrl,
    int DayCount,
    int WeekCount,
    decimal DailyRate,
    decimal WeeklyRate,
    decimal GrossLine,
    bool WithDriver,
    decimal DriverDailyFee)
{
    public decimal DriverLineTotal => WithDriver ? DayCount * DriverDailyFee : 0m;
}

public sealed class CheckoutViewModel
{
    public int? RequestId { get; init; }
    public int ContractId { get; init; }
    public string ContractCode { get; init; } = "";
    public DateTime StartAt { get; init; }
    public DateTime EndAt { get; init; }
    public DateTime? HoldUntil { get; init; }
    public string PickupLocationName { get; init; } = "";
    public string PickupLocationAddress { get; init; } = "";
    public string ReturnLocationName { get; init; } = "";
    public string ReturnLocationAddress { get; init; } = "";
    public string CustomerName { get; init; } = "";
    public string CustomerEmail { get; init; } = "";
    public string? CustomerPhone { get; init; }
    public string? CustomerAddress { get; init; }
    public IReadOnlyList<CheckoutVehicleLine> Lines { get; init; } = [];
    public decimal GrossAmount { get; init; }
    public decimal DiscountAmount { get; init; }
    public string? PromotionName { get; init; }
    public decimal DriverAmount { get; init; }
    public decimal VatRate { get; init; }
    public decimal VatAmount { get; init; }
    public decimal TotalPayable { get; init; }
    public decimal DepositRequired { get; init; }
    public decimal DepositPaid { get; init; }
    public decimal DepositRemaining => Math.Max(0m, DepositRequired - DepositPaid);
    public string SelectedMethod { get; init; } = "Chuyển khoản";
    public string? ErrorMessage { get; init; }
}
