using Relativity.Telemetry.APM;

namespace SampleRap.Services
{
	public interface IHealthCheck
	{
		HealthCheckOperationResult CheckHealth();
	}
}
