/// Words that say how or when, and leave out what. Add one here to ban it.
const wordsWithoutNoun = {
  ...{'at', 'by', 'from', 'to', 'until', 'on', 'out', 'before', 'after'},
  ...{'now', 'later', 'early', 'late', 'again', 'back', 'next', 'previous'},
  ...{'first', 'last', 'recent', 'current', 'old', 'new', 'best', 'nearest'},
  ...{'left', 'right', 'other', 'others', 'rest', 'whole', 'all', 'both'},
  ...{'one', 'two', 'three', 'same', 'own', 'known', 'missing', 'wrong'},
  ...{'added', 'asked', 'changed', 'connected', 'dropped', 'edited'},
  ...{'expected', 'faded', 'fingered', 'found', 'given', 'heard', 'kept'},
  ...{'loaded', 'made', 'needed', 'open', 'opened', 'passed', 'picked'},
  ...{'placed', 'played', 'prepared', 'pressed', 'released', 'removed'},
  ...{'saved', 'shown', 'signed', 'started', 'struck', 'used', 'wanted'},
  ...{'written', 'listening', 'playing', 'learning', 'muted'},
};

/// These read well as a named parameter: `start(from: 3, until: 8)`.
const wordsFineAsNamedParameter = {'from', 'to', 'until'};
