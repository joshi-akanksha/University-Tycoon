-- round 1, turn 3a: pradyumn rolls a 6
update player
set player_last_roll = 6
where player_name = 'pradyumn';

-- round 1, turn 3b: pradyumn rolls again, this time a 4
update player
set player_last_roll = 4
where player_name = 'pradyumn';

