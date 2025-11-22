-module(lab1).
-export([power/2]).


power(A,1) -> A;
power(A,B) -> power(A,B-1) * A.

