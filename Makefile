APP     := big-alloy-merge
VERSION := $(shell python3 -c "from version import VERSION; print(VERSION.lstrip('v'))")

.PHONY: all run deb appimage clean

all: deb appimage

run:
	python3 main.py

deb:
	./build-deb.sh

appimage:
	./build-appimage.sh

install:
	pip install pygame-ce
	pip install -e .

uninstall:
	-pip uninstall -y big-alloy-merge

clean:
	rm -rf dist build *.spec __pycache__ */__pycache__
	rm -f ../$(APP)_*.deb
	rm -f ~/Big_Alloy_Merge_*.AppImage

info:
	@echo "$(APP) v$(VERSION)"
	@echo ""
	@echo "Available targets:"
	@echo "  make run       — Run directly with python3 main.py"
	@echo "  make deb       — Build .deb package"
	@echo "  make appimage  — Build AppImage"
	@echo "  make install   — pip install in editable mode"
	@echo "  make clean     — Remove build artifacts"
	@echo "  make info      — Show this help"
