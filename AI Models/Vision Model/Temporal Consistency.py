class TemporalConsistency:

    def __init__(self, required_frames=3):
        self.counter = 0
        self.required_frames = required_frames

    def update(self, detected):

        if detected:
            self.counter += 1
        else:
            self.counter = max(0, self.counter - 1)

        return self.counter >= self.required_frames