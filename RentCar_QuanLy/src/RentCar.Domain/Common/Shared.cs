namespace RentCar.Domain.Common;

///                                                                                  
public static class VietnamTime
{
                                                                                                        
    public static DateTime Now => FromUtc(new DateTime(DateTime.UtcNow.Ticks / TimeSpan.TicksPerSecond * TimeSpan.TicksPerSecond, DateTimeKind.Utc));
    public static DateTime ToUtc(DateTime vietnam) => DateTime.SpecifyKind(vietnam.AddHours(-7), DateTimeKind.Utc);
    public static DateTime FromUtc(DateTime utc) => DateTime.SpecifyKind(utc.AddHours(7), DateTimeKind.Unspecified);
}

///                                                                                                                        
public sealed class DomainException(string message, int statusCode = 400) : Exception(message)
{
    public int StatusCode { get; } = statusCode;
}

///                                                                                                    
public sealed class FieldValidationException(IDictionary<string, string> errors) : Exception("Dữ liệu chưa hợp lệ.")
{
    public IDictionary<string, string> Errors { get; } = new Dictionary<string, string>(errors);
}
