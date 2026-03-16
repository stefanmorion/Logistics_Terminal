-module(logistics).
-export([start/0]).

-record(shipment, {id, weight, destination, status}).
start() ->
    Shipments = seeder(),
    menu(Shipments).

menu(Shipments) ->
    io:format("~n1. View All | 2. Filter | 3. Stats | 4. Dispatch | 5. Exit~n"),
    Input = io:get_line("Selection> "),
    Stripped = string:trim(Input),
    case parse_int(Stripped) of
        {ok, Option} ->
            handle_option(Option, Shipments);
        error ->
            io:format("Error: Please enter a number. ~n"),
            menu(Shipments)
    end.
handle_option(1, Shipments) ->
    view_all(Shipments);
handle_option(2, Shipments) ->
    filter_shipments(Shipments);
handle_option(3, Shipments) ->
    show_stats(Shipments);
handle_option(4, Shipments) ->
    dispatch_shipments(Shipments);
handle_option(5, _) ->
    exit_app();
handle_option(_, Shipments) ->
    handle_bad_option(Shipments).
parse_int(Str) ->
    try list_to_integer(Str) of
        Int -> {ok, Int}
    catch
        error:badarg -> error
    end.
seeder() ->
    [
        #shipment{id=1, weight=50, destination=belgrade, status=pending},
        #shipment{id=2, weight=10, destination=belgrade, status=pending},
        #shipment{id=3, weight=4, destination=moscow, status=in_transit},
        #shipment{id=4, weight=22, destination=subotica, status=delivered},
        #shipment{id=5, weight=17, destination=kragujevac, status=in_transit},
        #shipment{id=6, weight=100, destination=nis, status=pending},
        #shipment{id=7, weight=2, destination=berlin, status=delivered},
        #shipment{id=8, weight=19, destination=paris, status=delivered},
        #shipment{id=9, weight=44, destination=london, status=in_transit},
        #shipment{id=10, weight=30, destination=barcelona, status=in_transit}
    ].
print_shipment(#shipment{id=Id, weight=Weight, destination=Destination, status=Status}) ->
    io:format("ID: ~p | Weight: ~p | Destination: ~p | Status: ~p~n", [Id,Weight,Destination,Status]).
view_all(Shipments) ->
    printAll(Shipments),
    menu(Shipments).
filter_shipments(Shipments) ->
    io:format("Enter destination: ~n"),
    Destination = string:trim(io:get_line("Selection> ")),
    FilteredList = filter_by_dest(Shipments, Destination),
    case FilteredList of
        [] -> io:format("Error: No shipments found for ~s~n", [Destination]);
        _ -> printAll(FilteredList)
    end,
    menu(Shipments).
show_stats(Shipments) ->
    Delivered = total_delivered(Shipments),
    case calculate_stats(Shipments) of
        {ok,Result} ->
            io:format("Stats: Total pending weight: ~pkg | Total delivered: ~p~n", [Result, Delivered]);
        error ->
            io:format("Error: Some Weight is negative! Use option 1 to find it.~n")
        end,
    menu(Shipments).
dispatch_shipments(Shipments) ->
    NewShipments = dispatch_all(Shipments),
    io:format("Action: All pending shipments moved to 'in_transit'.~n"),
    menu(NewShipments).
exit_app() ->
    io:format("Action: Leaving the app.~n"),
    ok.
handle_bad_option(Shipments) ->
    io:format("Bad option, use one of the numbers [1,2,3,4,5].~n"),
    menu(Shipments).
printAll([]) -> ok;
printAll([H|T]) ->
    print_shipment(H),
    printAll(T).
calculate_stats(Shipments) ->
    try lists:foldl(fun(#shipment{weight=Weight, status=pending}, Acc) when Weight > 0 -> Weight + Acc;
    (#shipment{weight=Weight}, _Acc) when Weight =< 0 -> 
        erlang:error(invalid_weight);
    (_, Acc) ->
        Acc
    end, 0, Shipments)
    of
        Total -> {ok,Total}
    catch
        error:invalid_weight ->
            error
    end.
total_delivered(Shipments) ->
    lists:foldl(fun(#shipment{status=delivered}, Acc) -> 1 + Acc;
    (_, Acc) -> 
        Acc
    end, 0, Shipments).
dispatch_all(Shipments) ->
    lists:map(fun(#shipment{id=Id, weight=Weight, destination=Destination, status=pending}) -> #shipment{id=Id, weight=Weight, destination=Destination,status=in_transit};
    (A) -> A end, Shipments).
filter_by_dest(Shipments, Destination) ->
    lists:filter(fun(#shipment{destination=DestinationCheck}) ->
                   atom_to_list(DestinationCheck) =:= Destination end, Shipments).