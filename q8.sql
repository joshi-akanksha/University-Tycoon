-- round 2, turn 4a: ruth rolls a 6
update player
set player_last_roll = 6
where player_name = 'ruth';

-- round 2, turn 4b: ruth rolls again, this time a 1
update player
set player_last_roll = 1
where player_name = 'ruth';