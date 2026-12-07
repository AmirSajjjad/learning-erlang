-module(recursion_basics).

-export([
    sum/1,   
    reverse_list/1,
    factorial/1,
    count_elements/1,
    find_max/1,
    flatten/1
]).
-export_type([
    response/1
]).

-type response(T) :: {ok, T} | {error, term()}.


%% sum list of numbers
-spec sum(term()) -> response(number()).
sum(N) when is_list(N) -> {ok, sum(N,0)};
sum(_) -> {error, "Invalid Input. Input must be list of integers"}.

-spec sum(list(), number()) -> number().
sum([], Total) -> Total;
sum([Head | Tail], Total) when is_number(Head)-> sum(Tail, Total + Head);
sum([Head | Tail], Total) -> 
    io:format("Invalid list parameter \"~p\" and skipped.~n", [Head]),
    sum(Tail, Total).


%% reverse list
-spec reverse_list(list()) -> response(list()).
reverse_list(List) when is_list(List)-> {ok, reverse_list(List, [])};
reverse_list(_) -> {error, "Invalid Input. Input must be a list"}.

-spec reverse_list(list(), list()) -> list().
reverse_list([], Acc) -> Acc;
reverse_list([Head | Tail], Acc) -> reverse_list(Tail, [Head | Acc]).


%% factorial of a integer
-spec factorial(integer()) -> response(integer()).
factorial(N) when is_integer(N), N >= 0 -> {ok, factorial(N, 1)};
factorial(_) -> {error, "invalid Input. Input must be integer and posetive"}.

-spec factorial(integer(), integer()) -> integer().
factorial(0, Acc) -> Acc;
factorial(N, Acc) -> factorial(N-1, Acc * N).


%% counts of a list elemets
-spec count_elements(list()) -> response(integer()).
count_elements(List) when is_list(List) -> {ok, count_elements(List, 0)};
count_elements(_) -> {error, "Input must be list"}.

-spec count_elements(list(), integer()) -> integer().
count_elements([], Acc) -> Acc;
count_elements([_|Tail], Acc) -> count_elements(Tail, Acc + 1).


%% find max number in a list
-spec find_max(list()) -> response(number()).
find_max([]) -> {error, empty_list};
find_max([Head | Tail]) when is_number(Head) -> find_max(Tail, Head);
find_max(_) -> {error, invalid_input}.

-spec find_max(list(), number()) -> response(number()).
find_max([], Acc) -> {ok, Acc};
find_max([Head | Tail], Acc) when is_number(Head), Head > Acc -> find_max(Tail, Head);
find_max([Head | Tail], Acc) when is_number(Head) -> find_max(Tail, Acc);
find_max(_, _) -> {error, invalid_input}.


%% Flatten a nested list into a single-level list.
-spec flatten(list()) -> response(list()).
flatten([]) -> {ok, []};
flatten([Head | Tail]) -> {ok, flatten(Tail, Head, [])};
flatten(_) -> {error, "invalid input. input must be a list"}.

-spec flatten(list(), term(), list()) -> list().
flatten([], Item, Result) -> Result ++ [Item];
flatten(List, [Head|Tail], Result) when is_list(Head) -> 
    flatten(Tail++List, Head, Result);
flatten(List, [Head|Tail], Result) -> 
    flatten(List, Tail, Result ++ [Head]);
flatten([Head|Tail], [], Result) -> flatten(Tail, Head, Result);
flatten([Head|Tail], Item, Result) -> flatten(Tail, Head, Result ++ [Item]).

