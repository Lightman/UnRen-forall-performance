# Made by (SM) aka JoeLurmel @ f95zone.to

init 999 python:

    # Mandatory
    _preferences.allow_skipping = True
    renpy.config.allow_skipping = True

    try:
        config.keymap['skip'] = [ 'K_LCTRL', 'K_RCTRL' ]
    except:
        pass

    # Unseen Text
    _preferences.skip_unseen = True
    renpy.game.preferences.skip_unseen = True

    # After Choices
    _preferences.skip_after_choices = True
    renpy.game.preferences.skip_after_choices = True

    # Transitions
    _preferences.transitions = 0

    # Allow Fast skipping
    renpy.config.fast_skipping = True

    # From Jason: Coming of age
    persistent.game_completed = True
