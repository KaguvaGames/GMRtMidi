if (--refresh_timer <= 0)
{
    inputs = rtm_list_inputs();
    outputs = rtm_list_outputs();
    refresh_timer = 30;
}
