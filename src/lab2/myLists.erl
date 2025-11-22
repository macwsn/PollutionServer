-module(myLists).

-export([contains/2,duplicateElements/1,sumFloat/1,sumFloat2/1]).

contains(_,[])->false;
contains(V,[H|T])-> contains(V,T) or (V == H).

duplicateElements([])->[];
duplicateElements([H|T]) -> [H,H] ++ duplicateElements(T).

sumFloat([]) -> 0.0;
sumFloat([H|T])-> case H of
                  H when is_float(H) -> H + sumFloat(T);
                   _ -> sumFloat(T)
                  end.

sumFloat2(List)->sumFloat2(List,0).

sumFloat2([],Val) -> Val;
sumFloat2([H|T],Val)-> case H of
                    H when is_float(H) -> sumFloat2(T,Val + H);
                    _ -> sumFloat2(T,Val)
                  end.