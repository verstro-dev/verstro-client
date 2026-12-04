package main

import (
	"errors"
	"fmt"
	"os"
	"os/exec"
	"path"
	"path/filepath"
	"strconv"
	"strings"
)

func main() {
	if err := run(os.Args[1:]); err != nil {
		var exit *exec.ExitError
		if errors.As(err, &exit) {
			os.Exit(exit.ExitCode())
		}
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}

func run(args []string) error {
	if len(args) == 0 {
		return errors.New("expected a Go tool command")
	}
	tool, options := args[0], args[1:]
	name := strings.TrimSuffix(filepath.Base(tool), ".exe")
	if name == "link" {
		for i := 0; i+1 < len(options); i++ {
			if options[i] != "-importcfg" {
				continue
			}
			config, err := sanitizedConfig(options[i+1], os.Getenv("VERSTRO_GOMOBILE_MODULE_DIR"))
			if err != nil {
				return err
			}
			defer os.Remove(config)
			options[i+1] = config
			break
		}
	}
	command := exec.Command(tool, options...)
	command.Stdin, command.Stdout, command.Stderr = os.Stdin, os.Stdout, os.Stderr
	return command.Run()
}

func sanitizedConfig(configPath, coreDir string) (string, error) {
	data, err := os.ReadFile(configPath)
	if err != nil {
		return "", err
	}
	lines := strings.Split(string(data), "\n")
	for i, line := range lines {
		value, found := strings.CutPrefix(line, "modinfo ")
		if !found {
			continue
		}
		metadata, err := strconv.Unquote(value)
		if err != nil {
			return "", errors.New("invalid Go linker module metadata")
		}
		metadata, err = sanitizeReplacements(metadata, coreDir)
		if err != nil {
			return "", err
		}
		lines[i] = "modinfo " + strconv.Quote(metadata)
		return writeConfig(configPath, strings.Join(lines, "\n"))
	}
	return "", errors.New("Go linker configuration is missing module metadata")
}

// Gomobile needs absolute go.mod replacements. Build metadata records them
// separately, so it can identify the same packages by their repository paths.
func sanitizeReplacements(metadata, coreDir string) (string, error) {
	if !filepath.IsAbs(coreDir) {
		return "", errors.New("expected an absolute Core module directory")
	}
	lines := strings.Split(metadata, "\n")
	for i, line := range lines {
		value, found := strings.CutPrefix(line, "=>\t")
		replacement, version, valid := strings.Cut(value, "\t")
		if !found || !valid || !filepath.IsAbs(replacement) {
			continue
		}
		replacement, err := filepath.EvalSymlinks(replacement)
		if err != nil {
			return "", errors.New("could not resolve a local Go module replacement")
		}
		relative, err := filepath.Rel(coreDir, replacement)
		if err != nil || relative == ".." || strings.HasPrefix(relative, ".."+string(filepath.Separator)) {
			return "", errors.New("local Go module replacement is outside the Core module")
		}
		lines[i] = "=>\t./" + path.Join("core", filepath.ToSlash(relative)) + "\t" + version
	}
	return strings.Join(lines, "\n"), nil
}

func writeConfig(configPath, contents string) (string, error) {
	file, err := os.CreateTemp(filepath.Dir(configPath), "verstro-importcfg-")
	if err != nil {
		return "", err
	}
	_, writeErr := file.WriteString(contents)
	if err := errors.Join(writeErr, file.Close()); err != nil {
		_ = os.Remove(file.Name())
		return "", err
	}
	return file.Name(), nil
}
