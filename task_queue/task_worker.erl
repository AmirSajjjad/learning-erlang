-module(task_worker).
-export([
    start/1
]).


start(ManagerPid) ->
    loop(ManagerPid).

loop(ManagerPid) ->
    receive
        {execute, {Type, Reciever, Message}} ->
            Result = worker_send_notification(Type, Reciever, Message),

            ManagerPid ! {
                worker_done,
                self(),
                {Type, Reciever, Message},
                Result
            },

            loop(ManagerPid);

        stop ->
            io:format("Worker ~p stopped.~n", [self()]),
            ok
    end.

worker_send_notification(send_sms, PhoneNumber, Message) ->
    io:format("Sending SMS to <<< ~s >>> : ~s~n", [PhoneNumber, Message]),
    timer:sleep(2_000),  % 2s wait...
    io:format("Successfully send SMS to <<< ~s >>> : ~s~n", [PhoneNumber, Message]),
    ok;

worker_send_notification(send_sms_error, PhoneNumber, Message) ->
    io:format("Sending SMS to <<< ~s >>> : ~s~n", [PhoneNumber, Message]),
    timer:sleep(2_000),  % 2s wait...
    io:format("Failed to send sms to <<< ~s >>> : ~s~n", [PhoneNumber, Message]),
    {error, "failed"};

worker_send_notification(send_email, Email, Message) ->
    io:format("Sending Email to <<< ~s >>> : ~s~n", [Email, Message]),
    timer:sleep(3_000),  % 3s wait...
    io:format("Successfully send SMS to <<< ~s >>> : ~s~n", [Email, Message]),
    ok;

worker_send_notification(send_email_error, Email, Message) ->
    io:format("Sending Email to <<< ~s >>> : ~s~n", [Email, Message]),
    timer:sleep(3_000),  % 3s wait...
    io:format("Failed to send sms to <<< ~s >>> : ~s~n", [Email, Message]),
    {error, "failed"};

worker_send_notification(_, _Reciever, _Message) -> {error, "not_implemented"}.
