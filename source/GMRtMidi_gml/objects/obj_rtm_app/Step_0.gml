if (keyboard_check_pressed(vk_escape) && !instance_exists(obj_rtm_autotest))
{
    if (room != rm_rtm_menu) room_goto(rm_rtm_menu);
    else game_end();
}
