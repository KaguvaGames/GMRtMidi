// Arpeggio on the virtual output, 8 notes a second
if (arp && vout > 0)
{
    arp_time += delta_time / 1000000;
    if (arp_time >= 0.125)
    {
        arp_time -= 0.125;
        var _k = array_length(arp_notes);
        rtmidi_out_note_off(vout, 0, arp_notes[(arp_step + _k - 1) mod _k], 0);
        rtmidi_out_note_on(vout, 0, arp_notes[arp_step mod _k], 90);
        arp_step++;
    }
}
