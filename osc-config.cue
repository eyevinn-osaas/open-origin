// open-origin configuration, created on the first start of this instance.
// Edit it in the operator console; it is kept on the /data volume.
//
// The listeners are bound to loopback: a proxy in front of the node publishes
// /channels/ (delivery), /ingest/ (CMAF-Ingest) and everything else (console
// and API). Do not change them.
//
// Inputs that work here: hls-pull, srt in caller mode, and CMAF-Ingest with a
// path under /ingest/. UDP, RTP, SRT listener and RTMP cannot be reached.

listeners: {
	control: {host: "127.0.0.1", port: 18080}
	public: {host: "127.0.0.1", port: 18081}
	cmafIngest: {
		host: "127.0.0.1"
		port: 18082
		readTimeout: "0s"
		sourceIdleTimeout: "8s"
		auth: {mode: "bearer", credentialRef: env: "INGEST_TOKEN"}
	}
}

logging: {handler: "text", level: "info", utc: true}

node: {
	role:        "all-in-one"
	segdir:      "/data/segments"
	segdirQuota: "8GiB"
}

// A channel that is on air on generated test slate without any input, so that
// there is something to play right away. Remove it when you have your own.
channels: demo: {
	frameRate:       "25"
	segmentDuration: "2s"
	window:          "60s"

	inputs: main: {
		address: {transport: "udp", host: "127.0.0.1", port: 18090}
		tracks: [
			{name: "v720", kind: "video", bandwidth: 4_000_000, codec: "avc", resolution: "1280x720"},
			{name: "a-main", kind: "audio", bandwidth: 128_000, codec: "aac", channels: 2},
		]
	}

	filler: appearance: {pattern: "bars", overlay: true}
}
