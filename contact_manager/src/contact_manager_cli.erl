-module(contact_manager_cli).

-export([
    start/0
]).

%% Start the CLI application
start() ->
    State = contact_manager:new(),
    loop(State).


%% Main menu loop
loop(State) ->
    io:format("~n"),
    io:format("================================~n"),
    io:format("         CONTACT MANAGER        ~n"),
    io:format("================================~n"),
    io:format("1. Add Contact~n"),
    io:format("2. Get Contact~n"),
    io:format("3. Search Contacts~n"),
    io:format("4. Update Contact~n"),
    io:format("5. Remove Contact~n"),
    io:format("6. List Contacts~n"),
    io:format("7. Exit~n"),
    io:format("================================~n"),

    Choice = string:trim(io:get_line("Select an option: ")),

    handle_choice(Choice, State).


%% Handle user menu selection
handle_choice("1", State) ->
    NewState = add_contact(State),
    loop(NewState);

handle_choice("2", State) ->
    get_contact(State),
    loop(State);

handle_choice("3", State) ->
    search_contacts(State),
    loop(State);

handle_choice("4", State) ->
    NewState = update_contact(State),
    loop(NewState);

handle_choice("5", State) ->
    NewState = remove_contact(State),
    loop(NewState);

handle_choice("6", State) ->
    list_contacts(State),
    loop(State);

handle_choice("7", _State) ->
    io:format("Goodbye!~n"),
    ok;

handle_choice(_Choice, State) ->
    io:format("Invalid option. Please try again.~n"),
    loop(State).


%% Add a new contact
add_contact(State) ->
    io:format("~n--- Add Contact ---~n"),

    Name = read_input("Name: "),
    Phone = read_input("Phone: "),
    Email = read_input("Email: "),

    case contact_manager:add(State, Name, Phone, Email) of
        {ok, Id, NewState} ->
            io:format("Contact added successfully. ID: ~p~n", [Id]),
            NewState;

        {error, Reason} ->
            io:format("Failed to add contact: ~p~n", [Reason]),
            State
    end.


%% Get a contact by ID
get_contact(State) ->
    io:format("~n--- Get Contact ---~n"),

    case read_id("Contact ID: ") of
        {ok, Id} ->
            case contact_manager:get(State, Id) of
                {ok, Contact} ->
                    print_contact(Contact);

                {error, Reason} ->
                    io:format("Failed to get contact: ~p~n", [Reason])
            end;

        error ->
            io:format("Invalid contact ID.~n")
    end.


%% Search contacts by name
search_contacts(State) ->
    io:format("~n--- Search Contacts ---~n"),

    Query = read_input("Search name: "),

    case contact_manager:search(State, Query) of
        {ok, Contacts} ->
            print_contacts(maps:values(Contacts));

        {error, Reason} ->
            io:format("Search failed: ~p~n", [Reason])
    end.


%% Update an existing contact
update_contact(State) ->
    io:format("~n--- Update Contact ---~n"),

    case read_id("Contact ID: ") of
        {ok, Id} ->
            Name = read_input("New name: "),
            Phone = read_input("New phone: "),
            Email = read_input("New email: "),

            case contact_manager:update(
                State,
                Id,
                Name,
                Phone,
                Email
            ) of
                {ok, NewState} ->
                    io:format("Contact updated successfully.~n"),
                    NewState;

                {error, Reason} ->
                    io:format("Failed to update contact: ~p~n", [Reason]),
                    State
            end;

        error ->
            io:format("Invalid contact ID.~n"),
            State
    end.


%% Remove a contact
remove_contact(State) ->
    io:format("~n--- Remove Contact ---~n"),

    case read_id("Contact ID: ") of
        {ok, Id} ->
            case contact_manager:remove(State, Id) of
                {ok, NewState} ->
                    io:format("Contact removed successfully.~n"),
                    NewState;

                {error, Reason} ->
                    io:format("Failed to remove contact: ~p~n", [Reason]),
                    State
            end;

        error ->
            io:format("Invalid contact ID.~n"),
            State
    end.


%% List all contacts
list_contacts(State) ->
    io:format("~n--- Contact List ---~n"),

    case contact_manager:list(State) of
        {ok, Contacts} ->
            print_contacts(Contacts);

        {error, Reason} ->
            io:format("Failed to list contacts: ~p~n", [Reason])
    end.


%% Read a line from terminal and convert it to binary
read_input(Prompt) ->
    Input = io:get_line(Prompt),
    case Input of
        eof ->
            <<>>;

        _ ->
            unicode:characters_to_binary(string:trim(Input))
    end.


%% Read and validate a contact ID
read_id(Prompt) ->
    Input = string:trim(io:get_line(Prompt)),

    case string:to_integer(Input) of
        {Id, ""} when Id > 0 ->
            {ok, Id};

        _ ->
            error
    end.


%% Print a single contact
print_contact(Contact) ->
    io:format("~n"),
    io:format("------------------------------~n"),
    io:format("ID:    ~p~n", [maps:get(id, Contact)]),
    io:format("Name:  ~ts~n", [maps:get(name, Contact)]),
    io:format("Phone: ~ts~n", [maps:get(phone, Contact)]),
    io:format("Email: ~ts~n", [maps:get(email, Contact)]),
    io:format("------------------------------~n~n~n").


%% Print multiple contacts
print_contacts([]) ->
    io:format("No contacts found.~n");

print_contacts(Contacts) ->
    io:format("Found ~p contact(s):~n", [length(Contacts)]),

    lists:foreach(
        fun(Contact) ->
            print_contact(Contact)
        end,
        Contacts
    ).