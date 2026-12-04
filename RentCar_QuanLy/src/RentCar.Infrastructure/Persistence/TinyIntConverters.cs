using Microsoft.EntityFrameworkCore.Storage.ValueConversion;

namespace RentCar.Infrastructure.Persistence;

///          
                                                                               
                                                                                            
                                                                                                     
                            
              
internal static class TinyIntConverters
{
    public static readonly ValueConverter<int, byte> Required = new(
        v => checked((byte)v),
        v => (int)v);

    public static readonly ValueConverter<int?, byte?> Optional = new(
        v => v.HasValue ? (byte?)checked((byte)v.Value) : (byte?)null,
        v => v.HasValue ? (int?)v.Value : (int?)null);
}
