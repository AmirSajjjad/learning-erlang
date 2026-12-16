-module(task_queue_demo).

-export([run/0]).

run() ->
    PoolSize = 3,

    TaskQueueManagerPid = task_queue:start(PoolSize),

    Jobs = [
        {send_sms, "+989121111111", "Hello Alice"},
        {send_sms, "+989122222222", "Hello Bob"},
        {send_sms_error, "+989123333333", "Hello Charlie"},
        {send_email, "david@example.com", "Hello David"},
        {send_sms, "+989125555555", "Hello Eve"},
        {send_email, "frank@example.com", "Hello Frank"},
        {send_email_error, "george@example.com", "Hello George"}
    ],

    lists:foreach(
        fun(Payload) ->
            TaskQueueManagerPid ! {submit, Payload}
        end,
        Jobs
    ),

    io:format("All Jobs submitted.~n"),

    TaskQueueManagerPid.
