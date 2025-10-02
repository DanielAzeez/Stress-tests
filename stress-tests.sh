// Save each test in its own file and refer to stress-tests-docs.md to run. 

// ==================================================================
// Name: Quick Test
// File: quick-test.js
// Purpose: 2-minute quick test to verify everything works
// ==================================================================

import http from 'k6/http';
import { check, sleep } from 'k6';

export const options = {
  vus: 10,
  duration: '2m',
};

export default function () {
  const BASE_URL = 'https://danielazeez.online';
  
  let res = http.get(`${BASE_URL}/api/`);
  check(res, {
    'API is up': (r) => r.status === 200,
  });
  
  res = http.get(`${BASE_URL}/auth/login`);
  check(res, {
    'Frontend is up': (r) => r.status === 200,
  });
  
  sleep(1);
}


// ==================================================================
// Test name: Baseline Test (5 minutes)
// File: baseline-test.js
// Purpose: Establish normal performance metrics with light load
// ==================================================================

import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate } from 'k6/metrics';

const errorRate = new Rate('errors');

export const options = {
  stages: [
    { duration: '1m', target: 10 },   // Ramp up to 10 users
    { duration: '3m', target: 10 },   // Stay at 10 users
    { duration: '1m', target: 0 },    // Ramp down
  ],
  thresholds: {
    http_req_duration: ['p(95)<1000', 'p(99)<2000'],
    http_req_failed: ['rate<0.01'],
    errors: ['rate<0.01'],
  },
};

export default function () {
  const BASE_URL = 'https://danielazeez.online';
  
  // Test API health endpoint
  let res = http.get(`${BASE_URL}/api/`);
  const apiCheck = check(res, {
    'API status is 200': (r) => r.status === 200,
    'API response time < 500ms': (r) => r.timings.duration < 500,
    'API returns success': (r) => {
      try {
        return JSON.parse(r.body).success === true;
      } catch(e) {
        return false;
      }
    },
  });
  errorRate.add(!apiCheck);
  
  sleep(1);
  
  // Test frontend login page
  res = http.get(`${BASE_URL}/auth/login`);
  const feCheck = check(res, {
    'Frontend status is 200': (r) => r.status === 200,
    'Frontend response time < 1000ms': (r) => r.timings.duration < 1000,
  });
  errorRate.add(!feCheck);
  
  sleep(2);
}


// ==================================================================
// Test name: Load Test (15 minutes)
// File: load-test.js
// Purpose: Test at moderate sustained load
// ==================================================================

import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate } from 'k6/metrics';

const errorRate = new Rate('errors');

export const options = {
  stages: [
    { duration: '2m', target: 50 },   // Ramp up to 50 users
    { duration: '10m', target: 50 },  // Stay at 50 users
    { duration: '3m', target: 0 },    // Ramp down
  ],
  thresholds: {
    http_req_duration: ['p(95)<1000', 'p(99)<2000'],
    http_req_failed: ['rate<0.02'],
    errors: ['rate<0.02'],
  },
};

export default function () {
  const BASE_URL = 'https://danielazeez.online';
  
  // Test API
  let res = http.get(`${BASE_URL}/api/`);
  const apiCheck = check(res, {
    'API status is 200': (r) => r.status === 200,
    'API response time < 800ms': (r) => r.timings.duration < 800,
  });
  errorRate.add(!apiCheck);
  
  sleep(1);
  
  // Test frontend
  res = http.get(`${BASE_URL}/auth/login`);
  const feCheck = check(res, {
    'Frontend status is 200': (r) => r.status === 200,
  });
  errorRate.add(!feCheck);
  
  sleep(2);
}


// ==================================================================
// Test name: Stress Test (20 minutes)
// File: stress-test.js
// Purpose: Push system to find breaking point
// ==================================================================

import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate } from 'k6/metrics';

const errorRate = new Rate('errors');

export const options = {
  stages: [
    { duration: '2m', target: 100 },   // Ramp to 100
    { duration: '3m', target: 100 },   // Hold at 100
    { duration: '2m', target: 200 },   // Ramp to 200
    { duration: '3m', target: 200 },   // Hold at 200
    { duration: '2m', target: 300 },   // Ramp to 300
    { duration: '3m', target: 300 },   // Hold at 300
    { duration: '2m', target: 400 },   // Ramp to 400
    { duration: '3m', target: 400 },   // Hold at 400
    { duration: '2m', target: 0 },     // Ramp down
  ],
  thresholds: {
    http_req_duration: ['p(95)<2000'],
    http_req_failed: ['rate<0.05'],
  },
};

export default function () {
  const BASE_URL = 'https://danielazeez.online';
  
  // API test
  let res = http.get(`${BASE_URL}/api/`, {
    timeout: '10s',
  });
  const apiCheck = check(res, {
    'API responded': (r) => r.status !== 0,
    'API status is 2xx or 3xx': (r) => r.status >= 200 && r.status < 400,
  });
  errorRate.add(!apiCheck);
  
  sleep(1);
  
  // Frontend test
  res = http.get(`${BASE_URL}/auth/login`, {
    timeout: '10s',
  });
  const feCheck = check(res, {
    'Frontend responded': (r) => r.status !== 0,
    'Frontend status is 2xx or 3xx': (r) => r.status >= 200 && r.status < 400,
  });
  errorRate.add(!feCheck);
  
  sleep(1);
}


// ==================================================================
// Test name: Spike Test (10 minutes)
// File: spike-test.js
// Purpose: Simulate sudden traffic surge
// ==================================================================

import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate } from 'k6/metrics';

const errorRate = new Rate('errors');

export const options = {
  stages: [
    { duration: '1m', target: 50 },    // Normal load
    { duration: '30s', target: 300 },  // SUDDEN SPIKE
    { duration: '5m', target: 300 },   // Hold spike
    { duration: '30s', target: 50 },   // Drop back
    { duration: '2m', target: 50 },    // Recovery period
    { duration: '1m', target: 0 },     // Ramp down
  ],
  thresholds: {
    http_req_duration: ['p(95)<3000'],
    http_req_failed: ['rate<0.1'],
  },
};

export default function () {
  const BASE_URL = 'https://danielazeez.online';
  
  let res = http.get(`${BASE_URL}/api/`, {
    timeout: '15s',
  });
  check(res, {
    'API responded': (r) => r.status !== 0,
  });
  
  sleep(1);
  
  res = http.get(`${BASE_URL}/auth/login`, {
    timeout: '15s',
  });
  check(res, {
    'Frontend responded': (r) => r.status !== 0,
  });
  
  sleep(1);
}


// ==================================================================
// EXTREME STRESS TEST - FIND THE BREAKING POINT
// File: extreme-stress-test.js
// Purpose: Push the system until it breaks
// ==================================================================

import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate } from 'k6/metrics';

const errorRate = new Rate('errors');

export const options = {
  stages: [
    // Phase 1: Warm up
    { duration: '2m', target: 500 },    // Start strong at 500
    { duration: '2m', target: 500 },    // Hold at 500
    
    // Phase 2: Aggressive increase
    { duration: '2m', target: 1000 },   // Jump to 1,000 users
    { duration: '3m', target: 1000 },   // Hold at 1,000
    
    // Phase 3: Push harder
    { duration: '2m', target: 2000 },   // Jump to 2,000 users
    { duration: '3m', target: 2000 },   // Hold at 2,000
    
    // Phase 4: Push to extreme
    { duration: '2m', target: 5000 },   // Jump to 5,000 users
    { duration: '3m', target: 5000 },   // Hold at 5,000
    
    // Phase 5: MAXIMUM PRESSURE
    { duration: '2m', target: 10000 },  // Jump to 10,000 users
    { duration: '3m', target: 10000 },  // Hold at 10,000
    
    // Phase 6: Ramp down (if system survives!)
    { duration: '2m', target: 0 },
  ],
  
  // More lenient thresholds since we EXPECT failures
  thresholds: {
    http_req_duration: ['p(95)<5000'],  // Allow up to 5 seconds
    http_req_failed: ['rate<0.5'],      // Allow up to 50% failure rate
  },
};

export default function () {
  const BASE_URL = 'https://danielazeez.online';
  
  // API test
  let res = http.get(`${BASE_URL}/api/`, {
    timeout: '30s',  // Longer timeout since we expect slowness
  });
  
  const apiCheck = check(res, {
    'API responded': (r) => r.status !== 0,
    'API status is 2xx or 3xx': (r) => r.status >= 200 && r.status < 400,
  });
  errorRate.add(!apiCheck);
  
  sleep(0.5);  // Reduced sleep to increase pressure
  
  // Frontend test
  res = http.get(`${BASE_URL}/auth/login`, {
    timeout: '30s',
  });
  
  const feCheck = check(res, {
    'Frontend responded': (r) => r.status !== 0,
    'Frontend status is 2xx or 3xx': (r) => r.status >= 200 && r.status < 400,
  });
  errorRate.add(!feCheck);
  
  sleep(0.5);  // Reduced sleep to increase pressure
}
