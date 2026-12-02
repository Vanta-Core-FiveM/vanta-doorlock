local Translations = {
    notify = {
        no_access = 'You can\'t open this door',
        cant_unlock = 'This door can\'t be unlocked from here',
        pick_success = 'The lock gives way',
        pick_fail = 'You failed to pick the lock',
        pick_broke = 'Your lockpick broke',
        ram_police_only = 'Only on-duty police can use the stormram',
        ram_no_door = 'There is no locked door in front of you',
        ram_done = 'The door is broken open',
    },
    alert = {
        lockpick = 'Someone is picking a lock',
    },
    progress = {
        ramming = 'Ramming the door',
        cancel_hint = 'X to stop',
    },
    target = {
        lock = 'Lock door',
        unlock = 'Unlock door',
    },
    creator = {
        aim = 'Look at the door and press E (X to stop)',
        aim_second = 'Now look at the second door and press E',
        door_not_found = 'No door model there. If the door is see-through, aim at its frame',
        same_entity = 'Both doors can\'t be the same',
        door_registered = 'This door is already registered',
        exists = 'A door with this identifier already exists (%{id})',
        invalid = 'The door was not saved: %{reason}',
        write_failed = 'The door could not be written to the config file',
        saved = 'Door %{id} saved',
    },
    general = {
        locked = 'Locked',
        unlocked = 'Unlocked',
        locked_button = '[E] Locked',
        unlocked_button = '[E] Unlocked',
        keymapping_description = 'Lock or unlock a door',
        keymapping_remotetriggerdoor = 'Remote trigger a door',
        newdoor_command_description = 'Add a new door to the doorlock system (admin)',
        doordebug_command_description = 'Show door positions (admin)',
    },
}

Lang = Lang or Locale:new({
    phrases = Translations,
    warnOnMissing = true
})
