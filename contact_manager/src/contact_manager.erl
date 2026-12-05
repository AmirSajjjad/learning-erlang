-module(contact_manager).

-export([
    new/0,
    add/4,
    get/2,
    search/2,
    update/5,
    remove/2,
    list/1
]).


%% Create a new contact manager state
new() ->
    #{
        next_id => 1,
        contacts => #{}
    }.

%% ------------------------------------------------------------

%% Add a new contact
add(
    #{next_id := Id, contacts := Contacts} = State,
    Name,
    Phone,
    Email
)
when
    is_binary(Name),
    byte_size(Name) > 0,
    is_binary(Phone),
    byte_size(Phone) > 0,
    is_binary(Email),
    byte_size(Email) > 0
->
    Contact = #{
        id => Id,
        name => Name,
        phone => Phone,
        email => Email
    },

    NewContacts = Contacts#{Id => Contact},

    NewState = State#{
        next_id := Id + 1,
        contacts := NewContacts
    },

    {ok, Id, NewState};

add(_State, _Name, _Phone, _Email) -> {error, invalid_contact}.

%% ------------------------------------------------------------

%% get an exists contact
get(#{contacts := Contacts}, Id) ->
    case maps:find(Id, Contacts) of
        {ok, _Contact} = Result ->
            Result;
        error ->
            {error, invalid_contact}
        end;
get(_State, _Id) -> {error, invalid_contact}.

%% ------------------------------------------------------------

%% search for an contact name
search(#{contacts := Contacts}, Query)
when is_binary(Query), byte_size(Query) > 0 ->
    Matches = maps:filter(
        fun(_Id, Contact)->
            Name = maps:get(name, Contact),
            binary:match(Name, Query) =/= nomatch
        end,
        Contacts
    ),
    {ok, Matches};
      
search(_State, _Query) -> {error, invalid_query}.

%% ------------------------------------------------------------

%% update an exists contact
update(#{contacts := Contacts} = State, Id, Name, Phone, Email)
when 
    is_binary(Name), byte_size(Name) > 0,
    is_binary(Phone), byte_size(Phone) > 0,
    is_binary(Email), byte_size(Email) > 0
->
    case maps:find(Id, Contacts) of 
        {ok, Contact} ->
            NewContact = Contact#{
                name => Name,
                phone => Phone,
                email => Email
            },
            NewContacts = Contacts#{Id := NewContact},
            NewState = State#{contacts := NewContacts},
            {ok, NewState};
        error ->
            {error, invalid_contact}
    end;

update(_State, _Id, _Name, _Phone, _Email) ->
    {error, invalid_contact}.

%% ------------------------------------------------------------

%% remove an exists contact
remove(#{contacts := Contacts} = State, Id) ->
    case maps:take(Id, Contacts) of 
        {_Contact, NewContacts} ->
            NewState = State#{contacts:=NewContacts},
            {ok, NewState};
        error ->
            {error, invalid_contact}
        end;
remove(_Contacts, _Id) -> {error, invalid_contact}.

%% List all contacts
list(#{contacts := Contacts}) -> {ok, maps:values(Contacts)};
list(_State) -> {error, invalid_state}.
