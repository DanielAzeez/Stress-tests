# Performance Test Suite Documentation

This suite of K6 scripts tests different aspects of system performance for `https://danielazeez.online`. (Change endpoint to test for a different endpoint)
Each test focuses on a specific scenario: baseline, load, stress, extreme stress, spike, soak, or quick validation.

For consistency, every run records:

* Start and end timestamps
* Memory state (`free -h`)
* Console output (`.txt`)
* JSON metrics (`.json`)

---

## 1. Quick Test

**Purpose**:
A **2-minute smoke test** to confirm API and frontend endpoints are alive before running heavier scenarios.

**Run instructions**:

```bash
# Record state
echo "=== QUICK TEST STARTED ===" > quick-results.txt
date >> quick-results.txt
free -h >> quick-results.txt

# Run test
k6 run --out json=quick-results.json quick-test.js | tee quick-output.txt

# Record ending state
echo "=== QUICK TEST ENDED ===" >> quick-results.txt
date >> quick-results.txt
free -h >> quick-results.txt
```

## 2. Baseline Test

**Purpose**:
Establish normal performance under **light load (10 users)**. This test is the benchmark to compare all other tests against.

**Run instructions**:

```bash
# Record state
echo "=== BASELINE TEST STARTED ===" > baseline-results.txt
date >> baseline-results.txt
free -h >> baseline-results.txt

# Run test
k6 run --out json=baseline-results.json baseline-test.js | tee baseline-output.txt

# Record ending state
echo "=== BASELINE TEST ENDED ===" >> baseline-results.txt
date >> baseline-results.txt
free -h >> baseline-results.txt
```

---

## 3. Load Test

**Purpose**:
Run the system under **moderate sustained load (50 users for 10 minutes)** to measure stable throughput and latency.

**Run instructions**:

```bash
# Record state
echo "=== LOAD TEST STARTED ===" > load-results.txt
date >> load-results.txt
free -h >> load-results.txt

# Run test
k6 run --out json=load-results.json load-test.js | tee load-output.txt

# Record ending state
echo "=== LOAD TEST ENDED ===" >> load-results.txt
date >> load-results.txt
free -h >> load-results.txt
```

---

## 4. Stress Test

**Purpose**:
Gradually ramp up traffic **from 100 → 400 users** to find the system’s breaking point. Measures response degradation under increasing pressure.

**Run instructions**:

```bash
# Record state
echo "=== STRESS TEST STARTED ===" > stress-results.txt
date >> stress-results.txt
free -h >> stress-results.txt

# Run test
k6 run --out json=stress-results.json stress-test.js | tee stress-output.txt

# Record ending state
echo "=== STRESS TEST ENDED ===" >> stress-results.txt
date >> stress-results.txt
free -h >> stress-results.txt
```

---

## 5. Spike Test

**Purpose**:
Simulate a **sudden surge** in traffic (from 50 → 300 users in 30 seconds), then drop back down. Tests resilience to flash events (e.g., viral spikes).

**Run instructions**:

```bash
# Record state
echo "=== SPIKE TEST STARTED ===" > spike-results.txt
date >> spike-results.txt
free -h >> spike-results.txt

# Run test
k6 run --out json=spike-results.json spike-test.js | tee spike-output.txt

# Record ending state
echo "=== SPIKE TEST ENDED ===" >> spike-results.txt
date >> spike-results.txt
free -h >> spike-results.txt
```
---
## 6. Extreme Stress Test

**Purpose**:
Push the system to **catastrophic levels (up to 10,000 users)**. The goal is to find the **absolute maximum capacity** before failure. Failures are expected.

**Run instructions**:

```bash
# Record state
echo "=== EXTREME STRESS TEST STARTED ===" > extreme-results.txt
date >> extreme-results.txt
free -h >> extreme-results.txt

# Run test
k6 run --out json=extreme-results.json extreme-stress-test.js | tee extreme-output.txt

# Record ending state
echo "=== EXTREME STRESS TEST ENDED ===" >> extreme-results.txt
date >> extreme-results.txt
free -h >> extreme-results.txt
```


