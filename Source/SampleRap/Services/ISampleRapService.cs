using System;
using System.Threading.Tasks;
using Relativity.Kepler.Services;
using Relativity.Telemetry.APM;

namespace SampleRap.Services
{
	[WebService("Sample Rap Service Manager")]
	[ServiceAudience(Audience.Public)]
	public interface ISampleRapService : IDisposable
	{
		Task<bool> IsAlive();
		Task<HealthCheckOperationResult> PassHealthCheckAsync();
    }
}
