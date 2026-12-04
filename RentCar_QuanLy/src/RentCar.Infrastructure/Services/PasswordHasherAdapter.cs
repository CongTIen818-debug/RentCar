using Microsoft.AspNetCore.Identity;
using RentCar.Application.Abstractions;

namespace RentCar.Infrastructure.Services;

///          
                                                                                
                                                                                      
              
public sealed class PasswordHasherAdapter : IPasswordHasher
{
    private static readonly PasswordHasher<object> Hasher = new();

    public string Hash(string password) => Hasher.HashPassword(null!, password);

    public bool Verify(string hashedPassword, string password) =>
        Hasher.VerifyHashedPassword(null!, hashedPassword, password) != PasswordVerificationResult.Failed;
}
