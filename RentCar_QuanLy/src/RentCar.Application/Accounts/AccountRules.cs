using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using RentCar.Application.Auth;
using RentCar.Domain.Enums;
using RentCar.Domain.Rules;

namespace RentCar.Application.Accounts;

///                                                                                                              
public static class AccountRules
{
    private static readonly Regex EmailPattern = new(@"^[^@\s]+@[^@\s]+\.[^@\s]+$", RegexOptions.Compiled);
    private static readonly Regex PhonePattern = new(@"^0\d{9,10}$", RegexOptions.Compiled);

    ///                                                                                           
    public static readonly string[] StaffRoles = [RoleCodes.Admin, RoleCodes.Sales, RoleCodes.Handover, RoleCodes.Accounting];

    ///                                                                      
    public const int ResetCodeMinutes = 30;

    ///                                                                               
    public const int InvitationDays = 7;

                                                                    
    private const string CodeAlphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    private const int CodeLength = 12;

    public static bool IsValidEmail(string? value) => EmailPattern.IsMatch((value ?? "").Trim().ToLowerInvariant());

    public static bool IsValidPhone(string? value) => PhonePattern.IsMatch((value ?? "").Trim());

    public static bool IsStrongPassword(string? value) => AuthService.IsStrongPassword(value ?? "");

    public static bool IsValidLicenseClass(string? value) =>
        BookingRules.LicenseClasses.Contains((value ?? "").Trim().ToUpperInvariant());

    ///                                                                                                                  
    public static string NewCode()
    {
        var chars = new char[CodeLength];
        for (var i = 0; i < chars.Length; i++)
            chars[i] = CodeAlphabet[RandomNumberGenerator.GetInt32(CodeAlphabet.Length)];
        return new string(chars);
    }

    ///                                                                        
    public static string FormatCode(string code)
    {
        var raw = NormalizeCode(code);
        var parts = new List<string>();
        for (var i = 0; i < raw.Length; i += 4)
            parts.Add(raw.Substring(i, Math.Min(4, raw.Length - i)));
        return string.Join("-", parts);
    }

    ///                                                                                                 
    public static string NormalizeCode(string? input) =>
        new string((input ?? "").Where(char.IsLetterOrDigit).ToArray()).ToUpperInvariant();

    ///                                                                                              
    public static string HashCode(string code) =>
        Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(NormalizeCode(code))));

    ///                                                                                                       
    public static bool CodeMatches(string storedHash, string code) =>
        CryptographicOperations.FixedTimeEquals(
            Encoding.UTF8.GetBytes(storedHash), Encoding.UTF8.GetBytes(HashCode(code)));
}
