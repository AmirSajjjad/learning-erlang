-module(task_queue).

-export([
    start/1
]).

start(PoolSize) when is_integer(PoolSize), PoolSize > 0 ->
    spawn(fun() -> init(PoolSize) end).

init(PoolSize) ->
    WorkerPid = self(),
    Workers = [
        spawn(fun() -> task_worker:start(WorkerPid) end) || _ <- lists:seq(1, PoolSize)
    ],

    io:format("Task Queue Manager started with ~p workers.~n", [PoolSize]),

    loop(#{
        queue => queue:new(),
        workers => Workers,
        idle => Workers
    }).

    loop(State) ->
        receive
            {submit, Task} ->
                Queue = maps:get(queue, State),
                NewState = State#{ queue := queue:in(Task, Queue) },
                loop(dispatch(NewState));

            {worker_done, WorkerPid, Task, Result} ->
                io:format(
                    "Task completed by ~p | Task: ~p | Result: ~p~n",
                    [WorkerPid, Task, Result]
                ),

                IdleWorkers = maps:get(idle, State),

                NewState = State#{
                    idle := [WorkerPid | IdleWorkers]
                },

                loop(dispatch(NewState));

            stop ->
                io:format("Stopping Task Queue Manager...~n"),

                Workers = maps:get(workers, State),
                lists:foreach(fun(Pid) -> Pid ! stop end, Workers),
                ok
        end.

dispatch(State) ->
    Queue = maps:get(queue, State),
    IdleWorkers = maps:get(idle, State),

    case {queue:out(Queue), IdleWorkers} of

        {
            {{value, Task}, NewQueue},
            [WorkerPid | RestWorkers]
        } ->

            WorkerPid ! {execute, Task},

            NewState = State#{
                queue := NewQueue,
                idle := RestWorkers
            },

            dispatch(NewState);


        _ ->
            State
    end.
