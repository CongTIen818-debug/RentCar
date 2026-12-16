namespace RentCar.Models;

public record VehicleDetailsViewModel(
    VehicleSearchResult Car, IReadOnlyList<string> Images, VehicleProfile? Profile,
    DateTime? PickupAt, DateTime? ReturnAt, bool WithDriver = false, bool CanHaveDriver = false)
{
    public IReadOnlyList<PickupLocationOption> Locations { get; init; } = [];
    public int? PickupLocationId { get; init; }
}

public class VehicleProfile
{
    public string Name { get; set; } = "";
    public string Edition { get; set; } = "";
    public string Description { get; set; } = "";
    public Dictionary<string, string> Specifications { get; set; } = [];
    public string SourceName { get; set; } = "";
    public string SourceUrl { get; set; } = "";
}

public class VehiclePhoto
{
    public string ImageUrl { get; set; } = "";
}

public class UserVehicleBooking
{
    public string Kind { get; set; } = "";
    public int RecordId { get; set; }
    public string Code { get; set; } = "";
    public DateTime StartAt { get; set; }
    public DateTime EndAt { get; set; }
    public int Status { get; set; }

    public bool IsContract => string.Equals(Kind, "contract", StringComparison.OrdinalIgnoreCase);

    public string StatusLabel => IsContract
        ? Status switch { 0 => "Chờ xác nhận", 1 => "Đã xác nhận", 2 => "Đang thuê", _ => "Đang hiệu lực" }
        : "Chờ xử lý";
}

public class VehicleBusyRange
{
    public DateTime StartAt { get; set; }
    public DateTime EndAt { get; set; }
}

