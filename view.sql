-- ==========================================================
-- populate location table with corners, hearings, rags, and buildings in order of the board image
-- buildings with tuition fees, owners, and color groups

insert into location (
    location_name, location_type, location_description, 
    location_tuition_fee, location_owner, location_color_group
) values
    ('welcome week', 'corner', 'collect 100 credits on passing', null, null, null),
    ('kilburn', 'building', 'green building with 15 tuition fee', 15, 
        (select player_id from player where player_token = 
            (select token_id from token where token_name = 'pen')), 'green'),
    ('it', 'building', 'green building with 15 tuition fee', 15, 
        (select player_id from player where player_token = 
            (select token_id from token where token_name = 'certificate')), 'green'),
    ('hearing 1', 'hearing', 'fined 20 credits - guilty of malpractice', null, null, null),
    ('uni place', 'building', 'orange building with 25 tuition fee', 25, 
        (select player_id from player where player_token = 
            (select token_id from token where token_name = 'certificate')), 'orange'),
    ('ambs', 'building', 'orange building with 25 tuition fee', 25, 
        (select player_id from player where player_token = 
            (select token_id from token where token_name = 'mortarboard')), 'orange'),
    ('rag 1', 'rag', 'you win a fancy dress competition, awarded 15 credits', null, null, null),
    ('visitor suspension', 'corner', 'player is visiting suspension', null, null, null),
    ('crawford', 'building', 'blue building with 30 tuition fee', 30, 
        (select player_id from player where player_token = 
            (select token_id from token where token_name = 'book')), 'blue'),
    ('sugden', 'building', 'blue building with 30 tuition fee', 30, 
        (select player_id from player where player_token = 
            (select token_id from token where token_name = 'certificate')), 'blue'),
    ('ali g', 'corner', 'free resting', null, null, null),
    ('shopping precinct', 'building', 'brown building with 35 tuition fee', 35, null, 'brown'),
    ('mecd', 'building', 'brown building with 35 tuition fee', 35, 
        (select player_id from player where player_token = 
            (select token_id from token where token_name = 'mortarboard')), 'brown'),
    ('rag 2', 'rag', 'you receive a bursary and share it with friends, give all other players 10 credits', null, null, null),
    ('library', 'building', 'grey building with 40 tuition fee', 40, 
        (select player_id from player where player_token = 
            (select token_id from token where token_name = 'book')), 'grey'),
    ('sam alex', 'building', 'grey building with 40 tuition fee', 40, null, 'grey'),
    ('hearing 2', 'hearing', 'fined 25 credits - you are in rent arrears', null, null, null),
    ('you are suspended!', 'corner', 'player moves to suspension if landed on', null, null, null),
    ('museum', 'building', 'black building with 50 tuition fee', 50, 
        (select player_id from player where player_token = 
            (select token_id from token where token_name = 'book')), 'black'),
    ('whitworth hall', 'building', 'black building with 50 tuition fee', 50, 
        (select player_id from player where player_token = 
            (select token_id from token where token_name = 'pen')), 'black');

-- ==========================================================

-- populate token table with available tokens
insert into token (token_name) 
values 
    ('mortarboard'), 
    ('book'), 
    ('certificate'), 
    ('gown'), 
    ('laptop'), 
    ('pen');

-- ==========================================================

-- populate player table with players, their tokens, credits, and starting locations
insert into player (player_name, player_token, player_credits, player_location) 
values
    ('uli', (select token_id from token where token_name = 'mortarboard'), 
        590, (select location_id from location where location_name = 'kilburn')),
    ('ruth', (select token_id from token where token_name = 'pen'), 
        360, (select location_id from location where location_name = 'hearing 1')),
    ('pradyumn', (select token_id from token where token_name = 'book'), 
        465, (select location_id from location where location_name = 'ambs')),
    ('gareth', (select token_id from token where token_name = 'certificate'), 
        345, (select location_id from location where location_name = 'museum'));

-- ==========================================================

-- special table with special actions for corners, rags, and hearings
insert into special (special_location_id, special_action_description) 
values
    ((select location_id from location where location_name = 'welcome week'), 
        'collect 100 credits on passing'),
    ((select location_id from location where location_name = 'visitor suspension'), 
        'player is visiting suspension'),
    ((select location_id from location where location_name = 'you are suspended!'), 
        'player moves to suspension if landed on'),
    ((select location_id from location where location_name = 'ali g'), 
        'free resting'),
    ((select location_id from location where location_name = 'hearing 1'), 
        'fined 20 credits - guilty of malpractice'),
    ((select location_id from location where location_name = 'hearing 2'), 
        'fined 25 credits - you are in rent arrears'),
    ((select location_id from location where location_name = 'rag 1'), 
        'you win a fancy dress competition, awarded 15 credits'),
    ((select location_id from location where location_name = 'rag 2'), 
        'you receive a bursary and share it with friends, give all other players 10 credits');

-- ==========================================================

-- populate audittrail table with initial gameplay logging
insert into audittrail (audit_player_id, audit_round_number, audit_location_id, audit_credits_balance) 
values
    ((select player_id from player where player_name = 'uli'), 
        1, (select location_id from location where location_name = 'kilburn'), 590),
    ((select player_id from player where player_name = 'ruth'), 
        1, (select location_id from location where location_name = 'hearing 1'), 360),
    ((select player_id from player where player_name = 'pradyumn'), 
        1, (select location_id from location where location_name = 'ambs'), 465),
    ((select player_id from player where player_name = 'gareth'), 
        1, (select location_id from location where location_name = 'museum'), 345);

-- ==========================================================

-- update building ownership with correct player ids
update location 
set location_owner = (select player_id from player where player_name = 'ruth') 
where location_name = 'kilburn';

update location 
set location_owner = (select player_id from player where player_name = 'gareth') 
where location_name = 'it';

update location 
set location_owner = (select player_id from player where player_name = 'uli') 
where location_name = 'ambs';

update location 
set location_owner = (select player_id from player where player_name = 'gareth') 
where location_name = 'uni place';

update location 
set location_owner = (select player_id from player where player_name = 'pradyumn') 
where location_name = 'crawford';

update location 
set location_owner = (select player_id from player where player_name = 'gareth') 
where location_name = 'sugden';

update location 
set location_owner = (select player_id from player where player_name = 'uli') 
where location_name = 'mecd';

update location 
set location_owner = (select player_id from player where player_name = 'pradyumn') 
where location_name = 'library';

update location 
set location_owner = (select player_id from player where player_name = 'pradyumn') 
where location_name = 'museum';

update location 
set location_owner = (select player_id from player where player_name = 'ruth') 
where location_name = 'whitworth hall';
