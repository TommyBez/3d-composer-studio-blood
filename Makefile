SHELL := /bin/bash
.DEFAULT_GOAL := app
.NOTPARALLEL:
.PHONY: app icon bank bank-check test engine lab checks verify verify-audio showcase lint ai-check compare-models runtime compare compare-video windows launch-check

BLOOD_CMD := Scripts/blood
AUDIT := .build/Lab/Audit
LAB := .build/Lab/StudioLab
REFERENCE ?= ../3d-composer-studio-desktop/dist/Examples

$(AUDIT): $(wildcard Checks/*.blood) workspace.blood Scripts/blood
	mkdir -p .build/Lab
	$(BLOOD_CMD) build checks.main --release -o $@

runtime: $(AUDIT)
	$(BLOOD_CMD) check Lighting
	$(AUDIT) runtime

app: runtime
	mkdir -p .build/application
	$(BLOOD_CMD) build orbita.main --release --symbols -o .build/application/Orbita
	$(AUDIT) app

icon: $(AUDIT)
	$(BLOOD_CMD) build lab.main --release --symbols -o $(LAB)
	$(LAB) icon write

# Developer-only sample authoring. Only bank fetches missing recordings.
bank bank-check:
	mkdir -p .build/Lab
	$(BLOOD_CMD) build factory.main --release -o .build/Lab/Factory
	.build/Lab/Factory $(if $(filter bank,$@),bank,check)

engine:
	BLOOD_NO_VERDICT_CACHE=1 $(BLOOD_CMD) test -k 'pcm.' -k 'audio.' -k 'vocal.' --release

test: runtime
	$(AUDIT) phrase
	BLOOD_NO_VERDICT_CACHE=1 $(BLOOD_CMD) test --release

lint:
	$(BLOOD_CMD) check --all-errors
	$(BLOOD_CMD) lint
	shellcheck Scripts/blood

lab: runtime
	$(BLOOD_CMD) build lab.main --release --symbols -o $(LAB)
	$(LAB) assets

checks: app lab

# Optional numerical comparison. Core ML is only used as a reference.
compare-models: lab
	$(AUDIT) models
	$(AUDIT) phrase
	$(LAB) neural

windows: checks
	$(AUDIT) windows

# Opt-in because this opens a normal foreground window for a few seconds.
launch-check: checks
	$(AUDIT) launch

verify: test windows
	$(AUDIT) replay
	$(LAB) quality-replay
	$(LAB) session-cached-replay
	$(LAB) session-replay
	$(LAB) voice
	$(LAB) verify-geometry
	$(LAB) verify-stage
	$(LAB) editing

verify-audio: lab
	$(AUDIT) measurements
	$(LAB) tour
	$(LAB) backlit
	$(LAB) stems
	$(LAB) realtime

showcase: lab
	$(LAB) audio
	$(LAB) tour
	$(LAB) backlit
	$(LAB) examples
	$(LAB) stems
	$(LAB) movie default
	$(LAB) movie tour
	$(LAB) movie backlit
	$(LAB) package-examples
	$(AUDIT) examples

compare: lab
	$(LAB) compare-examples "$(REFERENCE)" dist/Examples

compare-video: $(AUDIT)
	$(AUDIT) movies "$(REFERENCE)" dist/Examples

# Opt-in only. This target sends two prompts and synthetic speech to AI Gateway.
ai-check: checks
	$(AUDIT) ai-check
