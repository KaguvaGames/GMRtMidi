if (loop_in > 0) rtmidi_in_close(loop_in);
if (vout > 0) { rtmidi_out_all_notes_off(vout); rtmidi_out_close(vout); }
if (vin > 0) rtmidi_in_close(vin);
