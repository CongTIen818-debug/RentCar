using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Storage;
using RentCar.Domain.Entities;

namespace RentCar.Application.Abstractions;

///                                                                                                                           
public interface IAppDbContext
{
    DbSet<Role> Roles { get; }
    DbSet<User> Users { get; }
    DbSet<DriverLicense> DriverLicenses { get; }
    DbSet<VehicleType> VehicleTypes { get; }
    DbSet<Vehicle> Vehicles { get; }
    DbSet<VehicleImage> VehicleImages { get; }
    DbSet<PickupLocation> PickupLocations { get; }
    DbSet<PriceRule> PriceRules { get; }
    DbSet<Promotion> Promotions { get; }
    DbSet<PromotionVehicle> PromotionVehicles { get; }
    DbSet<SurchargePolicy> SurchargePolicies { get; }
    DbSet<RentalRequest> RentalRequests { get; }
    DbSet<RentalContract> Contracts { get; }
    DbSet<ContractLine> ContractLines { get; }
    DbSet<ContractHistory> ContractHistories { get; }
    DbSet<Payment> Payments { get; }
    DbSet<AuditLog> AuditLogs { get; }
    DbSet<HandoverRecord> Handovers { get; }
    DbSet<HandoverImage> HandoverImages { get; }
    DbSet<StaffInvitation> StaffInvitations { get; }
    DbSet<MaintenanceSchedule> MaintenanceSchedules { get; }

    ///                                                                                                       
    Task<List<int>> AvailableVehicleIdsAsync(DateTime startAt, DateTime endAt, CancellationToken ct = default);

    Task<IDbContextTransaction> BeginTransactionAsync(CancellationToken ct = default);

    ///                                                                                                                        
    Task<int> ExecuteSqlAsync(FormattableString sql, CancellationToken ct = default);

    Task<int> SaveChangesAsync(CancellationToken ct = default);
}

///                                                                                            
public interface IPasswordHasher
{
    string Hash(string password);
    bool Verify(string hashedPassword, string password);
}

///          
                                                                                               
                                                    
              
public interface IEmailSender
{
    ///                                                                                  
    bool IsSimulated { get; }

    ///                                                                                                         
    Task<bool> SendAsync(string toEmail, string subject, string body, CancellationToken ct = default);
}
