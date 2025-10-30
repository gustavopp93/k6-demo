import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate } from 'k6/metrics';

// Custom metrics
const errorRate = new Rate('errors');

// Test configuration - SAFE defaults for local testing
export const options = {
  stages: [
    { duration: '10s', target: 2 },   // Ramp-up to 2 users (very light)
    { duration: '20s', target: 5 },   // Stay at 5 users (moderate)
    { duration: '10s', target: 0 },   // Ramp-down to 0 users
  ],
  thresholds: {
    http_req_duration: ['p(95)<2000'], // 95% of requests should be below 2s (relaxed)
    errors: ['rate<0.2'],               // Error rate should be below 20%
  },
  tags: {
    test_name: 'django_load_test',
  },
};

// Configuration - Points to localhost:8080
const BASE_URL = __ENV.DJANGO_URL || 'http://host.docker.internal:8080';

export default function () {
  // Test homepage
  let response = http.get(`${BASE_URL}/`);

  let success = check(response, {
    'status is 200': (r) => r.status === 200,
    'response time < 500ms': (r) => r.timings.duration < 500,
  });

  errorRate.add(!success);

  sleep(1);

  // Test API endpoint (adjust according to your Django app)
  response = http.get(`${BASE_URL}/api/`);

  success = check(response, {
    'api status is 200': (r) => r.status === 200,
    'api response time < 500ms': (r) => r.timings.duration < 500,
  });

  errorRate.add(!success);

  sleep(1);
}
