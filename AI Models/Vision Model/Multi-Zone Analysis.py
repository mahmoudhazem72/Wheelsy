def get_zone(box, frame_width, frame_height):
    x1, y1, x2, y2 = box

    center_x = (x1 + x2) / 2
    center_y = (y1 + y2) / 2

    # Horizontal zones
    if center_x < frame_width / 3:
        horizontal = "left"
    elif center_x < 2 * frame_width / 3:
        horizontal = "center"
    else:
        horizontal = "right"

    # Near / Far zones
    if center_y > frame_height * 0.7:
        distance_zone = "near"
    else:
        distance_zone = "far"

    return f"{horizontal}_{distance_zone}"