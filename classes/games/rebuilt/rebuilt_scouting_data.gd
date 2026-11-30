class_name StarlingScoutingDataRebuilt
extends StarlingScoutingData

const VERSION: int = 1

var auton_data: StarlingScoutingDataRebuiltAuto = StarlingScoutingDataRebuiltAuto.new()
var teleop_data: Dictionary[int, StarlingScoutingDataRebuiltTeleop] = {
    1: StarlingScoutingDataRebuiltTeleop.new(),
    2: StarlingScoutingDataRebuiltTeleop.new(),
    3: StarlingScoutingDataRebuiltTeleop.new(),
    4: StarlingScoutingDataRebuiltTeleop.new(),
    5: StarlingScoutingDataRebuiltTeleop.new(),
}

var driver_station: int = 1
var fouls: int = 0
var final_climb_level: int = 0

class StarlingScoutingDataRebuiltAuto:
    var left_starting_zone: bool = false
    var fueled_from_outpost: bool = false
    var fueled_from_depot: bool = false
    var fueled_from_center: bool = false
    var scored: int = 0
    var climb_level: int = 0

class StarlingScoutingDataRebuiltTeleop:
    var active_hub: StarlingEnums.AllianceColor

    var entered_center_through_bump: bool = false
    var exited_center_through_bump: bool = false
    var entered_center_through_trench: bool = false
    var exited_center_through_trench: bool = false

    var got_stuck: bool = false
    var got_unstuck: bool = false

    var fueled_from_outpost: bool = false
    var fueled_from_depot: bool = false
    var fueled_from_center: bool = false

    var scored: int = 0
    var scored_while_still: bool = false
    var scored_while_moving: bool = false

    var played_defense: bool = false