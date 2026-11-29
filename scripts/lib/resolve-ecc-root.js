'use strict';

/**
 * SmartFlow root resolver.
 *
 * Simplified from ECC's resolve-ecc-root.js — SmartFlow is NOT a Claude Code
 * plugin, so there is no CLAUDE_PLUGIN_ROOT, no ~/.claude/plugins/ tree, and no
 * plugin cache. Resolution uses:
 *
 *   1. WORKFLOW_ROOT env var (set by install script or user)
 *   2. Derivation from this module's location (scripts/lib/ → root is ../..)
 *   3. Fallback to process.cwd()
 *
 * @module resolve-ecc-root
 *   (Name kept for compatibility with existing require() paths in hook scripts)
 */

const fs = require('fs');
const path = require('path');

const WORKFLOW_ROOT_ENV = 'WORKFLOW_ROOT';

/**
 * Derive the workflow root from this module's location on disk.
 * This file lives at <root>/scripts/lib/resolve-ecc-root.js,
 * so root = path.resolve(__dirname, '..', '..').
 */
function deriveRootFromModuleLocation() {
  return path.resolve(__dirname, '..', '..');
}

/**
 * Resolve the SmartFlow root directory.
 *
 * @param {object} [options]
 * @param {string} [options.probe]  Relative path used to verify a candidate
 *                                  root contains what the caller needs.
 * @returns {string} Resolved workflow root path
 */
function resolveEccRoot(options = {}) {
  // 1. WORKFLOW_ROOT env var
  const envRoot = process.env[WORKFLOW_ROOT_ENV];
  if (envRoot && envRoot.trim()) {
    return envRoot.trim();
  }

  // 2. Derive from this module's location
  const derived = deriveRootFromModuleLocation();
  if (options.probe) {
    if (fs.existsSync(path.join(derived, options.probe))) {
      return derived;
    }
  } else {
    // No probe — check for sentinel: scripts/lib/utils.js should exist
    if (fs.existsSync(path.join(derived, 'scripts', 'lib', 'utils.js'))) {
      return derived;
    }
  }

  // 3. Fallback: cwd (least reliable but allows direct invocation)
  return process.cwd();
}

/**
 * Normalize a root path for the current platform.
 * On Windows, converts /c/foo to C:/foo.
 */
function normalizePluginRootForPlatform(rootDir, platform = process.platform) {
  if (platform !== 'win32' || typeof rootDir !== 'string') return rootDir;

  const match = rootDir.match(/^\/([a-zA-Z])(?:\/(.*))?$/);
  if (!match) return rootDir;

  const [, driveLetter, rest = ''] = match;
  return `${driveLetter.toUpperCase()}:/${rest}`;
}

module.exports = {
  resolveEccRoot,
  normalizePluginRootForPlatform,
  WORKFLOW_ROOT_ENV,
};