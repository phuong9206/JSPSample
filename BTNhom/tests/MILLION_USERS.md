# One-million-user capacity test

The local smoke runner intentionally refuses more than 500 requests or 32 concurrent requests and only accepts `localhost`. It verifies GET/POST behavior without turning a development machine into an uncontrolled load generator.

## Target profile

- Target scenario: 1,000,000 concurrently connected virtual sessions, split across an approved distributed load-generator fleet. This is not a request to create one million TCP connections from one workstation.
- Session-scale traffic: mostly guest room-list/search GETs with long think times so each virtual user keeps a session cookie without generating an uncontrolled request rate. This measures session storage and read capacity, not booking throughput.
- Transaction traffic: run separately with a small, pre-seeded set of synthetic accounts and unique dates. Do not mix a million booking writes into the session-capacity run.
- Ramp: step through 1k, 10k, 50k, 100k, 250k, 500k, then the agreed target; hold each step long enough to inspect saturation. Stop the run automatically on error-rate, latency, thread, heap, or database-connection thresholds.
- Before target load: deploy an isolated staging copy, use generated data, ensure booking writes cannot email/pay/notify real customers, configure distributed session storage or explicitly count sticky-session limits, and size Tomcat pools, database capacity, load generators, and network based on measured lower steps.
- Record p50/p95/p99 latency, status distribution, achieved requests per second, rejected connections, Tomcat busy threads/heap/GC, pool wait/active connections, slow SQL, CPU and network for every node.
- Acceptance thresholds must be agreed from the course/service SLO before the run. Verify no duplicate overlapping room bookings and no lost/corrupt records after each stage.
- Do not run this profile against a public or third-party host. This repository does not include or execute a million-client generator; the local machine and current single-node in-memory-session setup cannot validate that scale.

## Staged execution guide

1. Get written approval for the exact staging environment and test window. Use an isolated copy of the app and database, synthetic user data, and disabled email/payment/real-customer integrations. Never target production or a third-party host.
2. Decide what “one million users” means for the test: one million concurrent virtual sessions with think time is different from one million active requests per second. Agree on the SLOs and abort thresholds before starting.
3. Use an approved distributed load platform, such as Locust master/workers or the Grafana k6 Operator, with enough generator workers to avoid making the generators the bottleneck. Keep the target allowlisted to the isolated staging URL. Each virtual user should keep its own cookie jar. This app stores sessions in Tomcat memory, so use sticky sessions or explicitly deploy/test a shared session store before splitting traffic across nodes.
4. Verify capacity dependencies before ramping: database connection budget across every Tomcat pool, session memory/heap, file descriptors, network, and monitoring. Do not increase pool sizes without checking the database connection limit.
5. Start with the local bounded checks below, then stage the distributed run at 1k and 10k users. Continue only while error rate, p95/p99 latency, heap/GC, Tomcat busy threads, pool wait, database CPU, and slow-query rates remain within the agreed thresholds.
6. Increase through the listed ramp levels, holding each level for at least several minutes. Pause or abort on unexpected 5xx/403 rates, rising latency, exhausted pools, memory pressure, duplicate bookings, or generator saturation. Do not jump directly from a local smoke test to one million users.
7. Save the load-platform report and server/database metrics for each stage. After the run, verify database integrity and delete all generated users/bookings from the isolated test database.

For example, one million virtual users with a mean 60-second think time can still produce roughly 16,700 requests/second. Size the approved distributed fleet and target from measured lower stages, not this estimate alone.

## Local checks

From the project directory, after starting the application:

```powershell
powershell -ExecutionPolicy Bypass -File tests/security-smoke.ps1
powershell -ExecutionPolicy Bypass -File tests/load-smoke.ps1 -Requests 120 -Concurrency 16
```

The load smoke makes a bounded mix of room GETs and CSRF-rejected logout POSTs. It is a regression/sanity check, not a capacity claim.