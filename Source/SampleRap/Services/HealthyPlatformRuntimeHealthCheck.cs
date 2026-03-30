using Relativity.Telemetry.APM;

namespace SampleRap.Services
{
	public class HealthyPlatformRuntimeHealthCheck : IHealthCheck
	{
		public HealthCheckOperationResult CheckHealth()
		{
			return new HealthCheckOperationResult(true, "Successful RAP Build Service is healthy!");
		}
	}
}
