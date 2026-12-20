# vaibe_piano_contracts

What Vaibe Piano and its server (`../vaibe_piano_server`) send each other, as JSON: the requests and answers of each route (`OnlineRouteEnum`), the month's token usage (`TokenUsageEntity`) and the errors (`OnlineErrorEntity`). Plain Dart, with no Flutter, so the server builds with the Dart SDK alone. Both depend on it by path.
