# SocialMediaScraper MCP — vfox plugin

Original MIT installation glue for the existing [SocialMediaScraper](https://socialmediascraper.org/) Node stdio MCP client. It does not turn the product into a new SDK or provide a hosted MCP endpoint. AI-assisted preparation and review are disclosed. Actual installation validation is **pending**; this source repository is not an official registry entry.

## What this installs

A fixed development archive **0.1.1**, preserving protocol `serverInfo.version` **0.1.0**, the dated **197-operation** catalog and all 13 original files. Four actual MCP tools: `search_operations`, `inspect_operation`, `preview_request`, `execute_request`. Local discovery/schema inspection/synthetic previews need no provider key and do not send data requests.

Prerequisites: **Linux, vfox >=1.1.0, existing Node >=20 and npm**. Windows/macOS are deliberately rejected by this plugin version. No Node installation is performed by these hooks. The original lock is SHA-verified, retained and copied byte-identically as package-lock.json for npm12; production dependencies are installed with lifecycle scripts disabled, then lock equality is checked. Installation downloads public source/dependencies, so it is not an offline installation or network sandbox.

## Install and run

A public release archive/manifest will be linked here only after actual disposable Ubuntu installation, original-source/license checks, MCP tests and uninstall pass. Until registry acceptance, do **not** assume `vfox add socialmediascraper-mcp` is available.

The native flow is `vfox add --source <published-plugin-zip-url>`, `vfox install socialmediascraper-mcp@0.1.1`, then `vfox exec socialmediascraper-mcp@0.1.1 -- socialmediascraper-mcp`. The command is an MCP stdin/stdout server; configure a compatible client rather than expecting an interactive help screen. Optional project selection is `vfox use --project socialmediascraper-mcp@0.1.1`; it writes that project's vfox version configuration.

`vfox exec socialmediascraper-mcp@0.1.1 -- socialmediascraper-mcp-check` runs the original 18 protocol assertions with synthetic input and paid execution forced off. Its historical success marker contains `HOMEBREW`; this plugin does not use Homebrew. These same cases across npm versions are not additional distinct tests.

For useful developer inputs, search a topic, inspect one returned operation and preview with its required parameters. See [the 20 scenario guides](https://github.com/aistudio12/socialmediascraper-mcp/blob/724ae6103d7f12b5212e3e60ad5399f2b64fd36e/docs/skills/index.md). No real-user payload or fabricated paid response is bundled.

## Costs, errors and limits

The MIT adapter is free software. [Real social-data execution](https://socialmediascraper.org/docs/) is a **separate paid service**, disabled by default, requiring the operator's own provider account/key, prepaid access, explicit opt-in, applicable price confirmation and positive process budget. A process budget is not an account-level billing cap. No account/key/credits are included. Verify current provider schemas/prices before any opt-in; this catalog is a dated snapshot.

Unsupported OS or archive versions, missing Node/npm, resource hash mismatch, npm failure and changed locks cause explicit failure. No lifecycle scripts or global npm/system shell-profile edits are made by this plugin. Native vfox performs the installation and selection in its own directories; hook tests alone do not prove installation. No GUI client/hosted OAuth/provider/model/paid calls are claimed tested.

Remove the version with `vfox uninstall socialmediascraper-mcp@0.1.1`, and the plugin with `vfox remove socialmediascraper-mcp`.

## Reproducible validation

The public workflow pins official vfox1.1.0 by SHA256 and Node22.23.5. It is designed to run actual Linux installation with npm10.9.9 and12.2.2, native hook tests, source13/dependencies8/license checks, same18 stdio assertions and native uninstall/remove. Results will be recorded only after the real jobs complete. Source code, preparation, runtime verification, registry request, merge/index publication and database ACK are separate states.

[Homepage](https://socialmediascraper.org/) · [Current API documentation](https://socialmediascraper.org/docs/)


## First observed validation (historical)

Run47057686972/source38227b674741474b2061dfc52ff75ebf85562e07 on vfox1.1.0/Node22.23.5 passed both native hook-test files and real public plugin addition in npm10.9.9 and12.2.2 jobs, then the unchanged original GitHub metadata-archive endpoint returned HTTP429 before PostInstall. No installation/installed MCP/uninstall/registry request was verified by that run. No immediate retry, proxy change or alternative host was used. Six local Node-VM negative guards separately checked duplicate source, tampered lock/test, preservation of pre-existing lock files and npm failure stopping launchers; they are not native installation evidence.

A documented native `vfox remove --yes` flag is used for non-interactive cleanup; matrix jobs are serialized. A later normal retry is allowed only after a backoff and original-endpoint availability check. This remains pending until actual install jobs pass.
