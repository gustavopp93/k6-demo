import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate } from 'k6/metrics';

const errorRate = new Rate('errors');

// Stress test - USE WITH CAUTION
// This will gradually increase load to find breaking points
export const options = {
  stages: [
    { duration: '30s', target: 5 },   // Warm up
    { duration: '1m', target: 10 },   // Moderate load
    { duration: '1m', target: 15 },   // High load
    { duration: '30s', target: 20 },  // Peak load (careful!)
    { duration: '1m', target: 0 },    // Recovery
  ],
  thresholds: {
    http_req_duration: ['p(95)<3000'],
    errors: ['rate<0.3'],
  },
  tags: {
    test_name: 'django_stress_test',
  },
};

const BASE_URL = __ENV.DJANGO_URL || 'http://host.docker.internal:8080';

export default function () {
  const response = http.get(`${BASE_URL}/`);

  const success = check(response, {
    'status is 200': (r) => r.status === 200,
    'response time OK': (r) => r.timings.duration < 3000,
  });

  errorRate.add(!success);

  sleep(1);
}
