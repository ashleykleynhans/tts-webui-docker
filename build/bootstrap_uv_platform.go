// Command bootstrap-uv-platform installs the uv platform on the first boot of
// the image. It runs the same installer as Tools > Installed, so the platform
// is what a UI install would leave: the pinned uv, Python 3.10.11 and the
// tools, platform.json with the detected GPU, and a model cache inside the
// install on /workspace.
//
// The Install button on an engine's own page cannot ask which GPU the uv
// platform is for. Without this, a fresh volume answers that install with
// "choose the GPU for the uv platform before it is installed" and installs
// nothing. Run it before the launcher starts; a second run finds platform.json
// and does nothing.
package main

import (
	"context"
	"flag"
	"fmt"
	"log"
	"os"
	"path/filepath"

	"github.com/rsxdalv/TTS-WebUI/core/internal/paths"
	"github.com/rsxdalv/TTS-WebUI/core/internal/platform/uv"
	"github.com/rsxdalv/TTS-WebUI/core/internal/serverpy/appenv"
	"github.com/rsxdalv/TTS-WebUI/core/internal/torchrows"
)

// modelCache is the self-contained model cache choice: downloads go under the
// install (data/model-cache), which is on /workspace for this image.
const modelCache = "self-contained"

func main() {
	rootDir := flag.String("root", "/workspace/TTS-WebUI", "install root")
	flag.Parse()

	root, err := paths.New(*rootDir)
	if err != nil {
		log.Fatalf("uv platform: %v", err)
	}

	platform := uv.New(uv.Options{Root: root})
	if platform.Status(context.Background()).Ready {
		log.Print("uv platform: already installed")
		return
	}

	// The same proposal the Extensions page shows: nvidia-smi or rocm-smi when
	// the pod has one, CPU otherwise.
	detected := torchrows.DetectHere(context.Background())
	log.Printf("uv platform: detected %s (%s)", detected.Label, detected.Reason)

	// The launcher's GPU step writes .gpu first, so the page that asks later
	// proposes the same choice.
	if err := os.MkdirAll(root.InstallerScripts(), 0o755); err != nil {
		log.Fatalf("uv platform: %v", err)
	}
	if err := os.WriteFile(root.MarkerFile(".gpu"), []byte(detected.Label), 0o644); err != nil {
		log.Fatalf("uv platform: writing .gpu: %v", err)
	}

	emit := func(line string) { log.Printf("uv platform: %s", line) }

	// Install() fetches Python and the tools (git, ffmpeg) at the same time, but
	// unpacking an ffmpeg .tar.xz runs the platform's Python. On a fast
	// connection the archive arrives before the Python does and the install
	// fails with "unpacking a .tar.xz needs the platform's Python". Install the
	// Python on its own first (no tools), then the tools with the Python there.
	pythonOnly := uv.New(uv.Options{Root: root, Tools: []uv.Tool{}}).
		WithGPU(detected.Label).WithModelCache(modelCache)
	pythonEmit := func(line string) {
		if line == "The uv platform is installed" {
			line = "Python is installed; the tools come next"
		}
		emit(line)
	}
	if err := pythonOnly.Install(context.Background(), pythonEmit); err != nil {
		log.Fatalf("uv platform: %v", err)
	}

	install := platform.WithGPU(detected.Label).WithModelCache(modelCache)
	if err := install.Install(context.Background(), emit); err != nil {
		log.Fatalf("uv platform: %v", err)
	}

	cacheDir := filepath.Join(root.Dir(), "data", "model-cache")
	if err := applyModelCache(root.Dir(), cacheDir); err != nil {
		log.Fatalf("uv platform: %v", err)
	}
	log.Printf("uv platform: model downloads go to %s", cacheDir)
}

// applyModelCache writes the .env values of the self-contained choice the same
// way extcatalog does for a UI install: HF_HOME and TORCH_HOME under the
// install so the models stay on the volume.
func applyModelCache(rootDir, cacheDir string) error {
	hf, torch := filepath.Join(cacheDir, "huggingface"), filepath.Join(cacheDir, "torch")
	for _, dir := range []string{hf, torch} {
		if err := os.MkdirAll(dir, 0o755); err != nil {
			return fmt.Errorf("model cache folder: %w", err)
		}
	}
	current, err := appenv.LoadModelLocations(rootDir)
	if err != nil {
		return fmt.Errorf("reading .env: %w", err)
	}
	// HUGGINGFACE_HUB_CACHE wins over HF_HOME, so it is cleared like the UI does.
	current.HuggingFaceHubCache, current.HFHome, current.TorchHome = "", hf, torch
	if err := appenv.SaveModelLocations(rootDir, current); err != nil {
		return fmt.Errorf("writing .env: %w", err)
	}
	return nil
}
