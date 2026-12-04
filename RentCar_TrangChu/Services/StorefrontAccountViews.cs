using Microsoft.AspNetCore.Mvc.Razor;
namespace RentCar.Services;

                                                                                                 
                                                                                            
                                                                                                
public sealed class StorefrontAccountViews : IViewLocationExpander
{
    public void PopulateValues(ViewLocationExpanderContext context) { }
    public IEnumerable<string> ExpandViewLocations(ViewLocationExpanderContext context, IEnumerable<string> locations) =>
        context.ControllerName == "Account"
            ? new[] { "/Views/Account/{0}.cshtml" }.Concat(locations)
            : locations;
}
