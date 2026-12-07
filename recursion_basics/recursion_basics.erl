-module(recursion_basics).

-export([
    sum/1,   
    reverse_list/1,
    factorial/1,
    count_elements/1,
    find_max/1,
    flatten/1
]).

sum(N) when is_list(N) -> sum(N,0);
sum(N) -> N.
sum(0, Total) -> Total;
sum([], Total) -> Total;
sum([Head | Tail], Total) -> sum(Tail, Total + Head);
sum(N, Total) -> sum(N -1, Total + N).

reverse_list(List) -> reverse_list(List, []).
reverse_list([], Acc) -> Acc;
reverse_list([Head | Tail], Acc) -> reverse_list(Tail, [Head | Acc]).

factorial(N) when is_integer(N), N >= 0 -> factorial(N, 1);
factorial(_) -> error.
factorial(0, Acc) -> Acc;
factorial(N, Acc) -> factorial(N-1, Acc * N).

count_elements([]) -> 0;
count_elements([_|Tail]) -> count_elements(Tail, 1).
count_elements([], Acc) -> Acc;
count_elements([_|Tail], Acc) -> count_elements(Tail, Acc + 1).

find_max([]) -> error;
find_max([Head|Tail]) -> find_max(Tail, Head).
find_max([], Acc) -> Acc;
find_max([Head | Tail], Acc) when Head > Acc -> find_max(Tail, Head);
find_max([_ | Tail], Acc) -> find_max(Tail, Acc).

flatten([]) -> [];
flatten([Head | Tail]) -> flatten(Tail, Head, []);
flatten(_) -> error.
flatten([], Item, Result) -> Result ++ [Item];
flatten(List, [Head|Tail], Result) when is_list(Head) -> 
    flatten(Tail++List, Head, Result);
flatten(List, [Head|Tail], Result) -> 
    flatten(List, Tail, Result ++ [Head]);
flatten([Head|Tail], [], Result) -> flatten(Tail, Head, Result);
flatten([Head|Tail], Item, Result) -> flatten(Tail, Head, Result ++ [Item]).

