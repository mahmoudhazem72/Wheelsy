def confidence_filter(confidence, zone):

    if "center" in zone:
        threshold = 0.45
    else:
        threshold = 0.65

    return confidence >= threshold