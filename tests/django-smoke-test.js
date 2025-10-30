import http from 'k6/http';
import { check, sleep } from 'k6';

// Minimal smoke test - just 1 user for 30 seconds
export const options = {
  vus: 1,
  duration: '30s',
  tags: {
    test_name: 'django_smoke_test',
  },
};

const BASE_URL = __ENV.DJANGO_URL || 'http://host.docker.internal:8080';

export default function () {
  const response = http.get(`${BASE_URL}/`);

  check(response, {
    'status is 200': (r) => r.status === 200,
    'page loads': (r) => r.body.length > 0,
  });

  sleep(2);
}
