// How the microphone finds the pitch: the strongest autocorrelation peak,
// or McLeod's method, which favours the note over its harmonics.
enum PitchDetectionMethodEnum { autocorrelation, mcleod }
