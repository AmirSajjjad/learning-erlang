# Erlang Task Manager

A small task manager implemented in Erlang to explore concurrency, process management, and message passing.

## Goal

The goal of this project is to build a simple Task Queue with a fixed-size Worker Pool.

Instead of creating a new process for every incoming task, the Task Manager maintains a limited number of workers that process tasks concurrently.

## How It Works

- **Task Queue Manager:** Receives tasks and manages the queue and worker pool.
- **Task Queue:** Stores pending tasks until a worker becomes available.
- **Workers:** Execute tasks independently and notify the manager when they finish.
- **Worker Pool:** Limits the number of concurrently executing tasks.

## How to Run

```erlang
task_queue_demo:run().
```

The demo starts a Task Queue Manager with a fixed-size worker pool and submits several SMS and Email tasks.

You can change the number of workers by modifying the `PoolSize` variable in `task_queue_demo.erl`.
