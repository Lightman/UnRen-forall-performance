# Made by (SM) aka JoeLurmel @ f95zone.to

init python:
    def always_enable_quick_menu():
        store.quick_menu = True
        renpy.show_screen("quick_menu")
    config.overlay_functions.append(always_enable_quick_menu)

    def force_quick_menu_on_interact():
        store.quick_menu = True
    config.interact_callbacks.append(force_quick_menu_on_interact)