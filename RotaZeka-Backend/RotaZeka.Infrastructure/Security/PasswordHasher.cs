using System.Security.Cryptography;
using System.Text;
using RotaZeka.Application.Common.Interfaces;

namespace RotaZeka.Infrastructure.Security;

public class PasswordHasher : IPasswordHasher
{
    public (byte[] Hash, byte[] Salt) CreateHash(string password)
    {
        var salt = RandomNumberGenerator.GetBytes(32);
        using var hmac = new HMACSHA256(salt);
        var hash = hmac.ComputeHash(Encoding.UTF8.GetBytes(password));
        return (hash, salt);
    }

    public bool Verify(string password, byte[] hash, byte[] salt)
    {
        using var hmac = new HMACSHA256(salt);
        var computed = hmac.ComputeHash(Encoding.UTF8.GetBytes(password));
        return CryptographicOperations.FixedTimeEquals(computed, hash);
    }
}