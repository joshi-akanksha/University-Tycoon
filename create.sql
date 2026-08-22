-- ==========================================================
--                      TABLE CREATION 
-- ==========================================================
-- table to store unique tokens for players
create table token (
    token_id integer primary key,         
    -- unique identifier for each token
    token_name text unique not null       
    -- name of the token (must be unique)
);

-- table to store player information
create table player (
    player_id integer primary key,                      
    -- unique identifier for each player
    player_name text unique not null,                   
    -- name of the player (must be unique)
    player_token integer unique not null,               
    -- token assigned to player (must be unique and references token table)
    player_credits integer default 0 
        check(player_credits >= 0),  
    -- player's credit balance, must be non-negative, default is 0
    player_location integer,                            
    -- current location of the player on the game board (references location table)
    player_last_roll integer 
        check(player_last_roll between 1 and 6),  
    -- last dice roll result (only values from 1 to 6 are allowed)
    player_suspended integer default 0 
        check(player_suspended in (0, 1)), 
    -- player suspension status (0 = not suspended, 1 = suspended)

    -- foreign key linking to token table to ensure player has a valid token
    foreign key (player_token) references token(token_id),

    -- foreign key linking to location table to ensure player is at a valid location
    foreign key (player_location) references location(location_id)
);

-- table to store location details on the game board
create table location (
    location_id integer primary key,                        
    -- unique identifier for each location
    location_name text unique not null,                     
    -- name of the location (must be unique)
    location_type text not null 
        check(location_type in ('building', 'corner', 'rag', 'hearing')), 
    -- type of location, with allowed types defined
    location_description text,                              
    -- optional description of the location
    location_tuition_fee integer 
        check(location_tuition_fee >= 0), 
    -- tuition fee for the location, if applicable (must be non-negative)
    location_owner integer default null,                   
    -- owner of the location, if any (references player table)
    location_color_group text,                              
    -- color group associated with the location (e.g., for grouping properties)

    -- foreign key linking to player table to denote ownership of a location
    foreign key (location_owner) references player(player_id)
);

-- table to store special actions associated with specific locations
create table special (
    special_id integer primary key,                            
    -- unique identifier for each special action
    special_location_id integer unique not null,               
    -- location associated with this special action (references location table)
    special_action_description text not null,                  
    -- description of the special action performed at this location

    -- foreign key linking to location table for ensuring valid association
    foreign key (special_location_id) references location(location_id)
);

-- table to track each player's actions in the game for auditing purposes
create table audittrail (
    audit_id integer primary key,                              
    -- unique identifier for each audit entry
    audit_player_id integer not null,                          
    -- player associated with this audit entry (references player table)
    audit_round_number integer not null,                       
    -- game round number at the time of the audit
    audit_location_id integer not null,                        
    -- location of the player at the time of the audit (references location table)
    audit_credits_balance integer not null,                    
    -- player's credit balance at the time of the audit
    timestamp datetime default current_timestamp,              
    -- timestamp of when the audit entry was recorded

    -- foreign key linking to player table for valid player association
    foreign key (audit_player_id) references player(player_id),

    -- foreign key linking to location table to ensure audit entry relates to a valid location
    foreign key (audit_location_id) references location(location_id)
);

-- table to log all transactions (credits gained or spent) for players
create table transaction_log (
    log_id integer primary key autoincrement,                  
    -- unique identifier for each transaction entry
    player_id integer,                                         
    -- player associated with the transaction (references player table)
    change_amount integer,                                     
    -- amount of credits changed (positive or negative)
    new_balance integer,                                       
    -- player's new balance after the transaction
    timestamp datetime default current_timestamp,              
    -- timestamp of when the transaction was recorded

    -- foreign key linking to player table for valid player association
    foreign key (player_id) references player(player_id)
);

-- ==========================================================
--                        triggers  
-- ==========================================================

create trigger auto_purchase_building
after update of player_location on player
when 
    (select location_owner from location where location_id = new.player_location) is null
    and (select location_type from location where location_id = new.player_location) = 'building'
begin
    -- step 1: deduct purchase price from player's credits
    update player
    set player_credits = player_credits - (select location_tuition_fee * 2 
                                           from location where location_id = new.player_location)
    where player_id = new.player_id
        and player_credits >= (select location_tuition_fee * 2 
                               from location where location_id = new.player_location);

    -- step 2: assign the building to the player
    update location
    set location_owner = new.player_id
    where location_id = new.player_location
        and (select player_credits from player where player_id = new.player_id) >= 
            (select location_tuition_fee * 2 from location where location_id = new.player_location);
end;

create trigger charge_rent_on_building
after update of player_location on player
when (select location_owner from location where location_id = new.player_location) is not null
    and (select location_owner from location where location_id = new.player_location) != new.player_id
begin
    -- deduct rent from the player who lands on a location owned by another player
    update player
    set player_credits = player_credits - 
        case
            when (select count(*) from location 
                  where location_owner = (select location_owner from location where location_id = new.player_location) 
                  and location_color_group = (select location_color_group from location where location_id = new.player_location)) 
                 = (select count(*) from location 
                    where location_color_group = (select location_color_group from location where location_id = new.player_location))
            then (select location_tuition_fee * 2 from location where location_id = new.player_location)
            else (select location_tuition_fee from location where location_id = new.player_location)
        end
    where player_id = new.player_id
        and player_credits >= 
            case
                when (select count(*) from location 
                      where location_owner = (select location_owner from location where location_id = new.player_location) 
                      and location_color_group = (select location_color_group from location where location_id = new.player_location)) 
                     = (select count(*) from location 
                        where location_color_group = (select location_color_group from location where location_id = new.player_location))
                then (select location_tuition_fee * 2 from location where location_id = new.player_location)
                else (select location_tuition_fee from location where location_id = new.player_location)
            end;

    -- credit the rent amount to the owner's account
    update player
    set player_credits = player_credits + 
        case
            when (select count(*) from location 
                  where location_owner = (select location_owner from location where location_id = new.player_location) 
                  and location_color_group = (select location_color_group from location where location_id = new.player_location)) 
                 = (select count(*) from location where location_color_group = (select location_color_group from location where location_id = new.player_location))
            then (select location_tuition_fee * 2 from location where location_id = new.player_location)
            else (select location_tuition_fee from location where location_id = new.player_location)
        end
    where player_id = (select location_owner from location where location_id = new.player_location);
end;

create trigger move_token_on_dice_roll
after update of player_last_roll on player
begin
    update player
    set player_location = 
        case 
            when (select count(*) from location) > 0 then 
                (player_location + player_last_roll) % (select count(*) from location)
            else player_location
        end
    where player_id = new.player_id
        and player_last_roll is not null
        and player_location is not null
        and exists (select 1 from location where location_id = (player_location + player_last_roll) % (select count(*) from location));
end;

create trigger log_transaction_on_credit_change
after update of player_credits on player
begin
    insert into transaction_log (player_id, change_amount, new_balance)
    values (
        new.player_id,
        new.player_credits - old.player_credits,
        new.player_credits
    );
end;

create trigger award_credits_on_passing_welcome_week
after update of player_location on player
for each row
when 
    (new.player_location < old.player_location)
begin
    update player
    set player_credits = player_credits + 100
    where player_id = new.player_id;
end;

create trigger execute_special_action
after update of player_location on player
when 
    (select location_type from location where location_id = new.player_location) in ('rag', 'hearing')
begin
    update player
    set player_credits = player_credits + 
        case
            when (select special_action_description from special where special_location_id = new.player_location) 
                 = 'fined 20 credits - guilty of malpractice' then -20
            when (select special_action_description from special where special_location_id = new.player_location) 
                 = 'fined 25 credits - you are in rent arrears' then -25
            when (select special_action_description from special where special_location_id = new.player_location) 
                 = 'you win a fancy dress competition, awarded 15 credits' then 15
            when (select special_action_description from special where special_location_id = new.player_location) 
                 = 'you receive a bursary and share it with your friends, give all other players 10 credits' then -10
            else 0
        end
    where player_id = new.player_id
        and player_credits >= 0;

    update player
    set player_credits = player_credits + 10
    where player_id != new.player_id
        and (select special_action_description from special where special_location_id = new.player_location) 
            = 'you receive a bursary and share it with your friends, give all other players 10 credits';
end;

create trigger handle_suspension_logic
after update of player_location, player_last_roll on player
begin
    update player
    set player_location = (select location_id from location where location_name = 'suspension')
    where player_id = new.player_id
        and new.player_location = (select location_id from location where location_name = 'you are suspended!')
        and player_location != (select location_id from location where location_name = 'suspension');

    update player
    set player_suspended = 0
    where player_id = new.player_id
        and new.player_last_roll = 6
        and new.player_suspended = 1;
end;

create trigger enforce_unique_token_selection
before insert on player
when (select count(*) from player where player_token = new.player_token) > 0
begin
    select raise(abort, 'token already selected by another player');
end;

-- ==========================================================
-----------------  ------- the end   ----------  ------------
-- ==========================================================
