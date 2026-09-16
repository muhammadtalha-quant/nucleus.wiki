# Working Model

This page explains the data flow and working model of Nucleus Architecture using the minimal template as the reference implementation. Since both the GNOME and KDE templates are built on top of the minimal template, the core data flow model remains consistent across all templates.

## Data Flow Diagram For Nucleus Architecture

> [!NOTE]
> The following diagram explains the data flow of minimal starter, it is
> fundamental to explain as all of the included starters are
> built on top of minimal starter.

```mermaid
graph TD
    A["flake.nix"] --> C["Common Configuration"]
    
    C --> C1["nixos-core/"]
    C --> C2["disko/"]
    C --> C3["...common_config_n"]
    
    C1 --> D["Feature Modules"]
    C2 --> D
    C3 --> D
    
    D --> D1["workstation/"]
    D --> D2["home-manager/"]
    D --> D3["...feature_n/"]
    
    D1 --> E["Host Configuration"]
    D2 --> E
    D3 --> E
    
    E --> E1["hosts/DESIRED_HOSTNAME/"]
    E --> E2["hosts/...host_n/"]
    
    E1 --> F["Final System Configuration For DESIRED_HOSTNAME"]
    E2 --> G["Final System Configuration For host_n"]
```

## Root Control Center

The root `flake.nix` in the repository root serves as the logical control center. It:

- Defines the three available templates: minimal, gnome, and kde
- Acts as the entry point for new users
- Specifies which template path to use for each variant
- Provides a unified interface for template selection

## Template-Level Flake

Each template has its own `flake.nix` (e.g., `minimal/flake.nix`) that:

- Declares the specific flake inputs needed for that template
- Imports the modular configuration structure
- Defines the outputs for the NixOS system
- Can be used independently without the root flake

## Common Configuration Layer

The `modules/common/` directory contains shared configuration applied to all machines using this template:

- Core NixOS setup - baseline system configuration
- Disk management - partitioning and mounting strategy
- Ensures consistency across all hosts

## Core NixOS Modules

The `nixos-core/` directory provides fundamental NixOS configuration:

- **bootloader.nix** - Bootloader configuration (GRUB, systemd-boot, etc.)
- **networking.nix** - Network interface setup and hostname
- **users.nix** - User account declarations and home directories
- **nix.nix** - Nix package manager settings and optimization
- **i18n.nix** - Internationalization, locale, and keyboard layout
- **nh.nix** - Nix helper tools configuration
- **core.nix** - Aggregates all core modules and re-exports them

These modules establish the foundation that all machines must have.

## Disk Configuration

The `disko/` directory contains declarative disk layout configurations:

**bare-ext4.nix** is provided as the default ext4 filesystem layout with typical partitioning. For other filesystems (Btrfs, ZFS, etc.) or advanced configurations (encryption, LVM, etc.), you should:

1. Refer to the [disko documentation](https://github.com/nix-community/disko)
2. Check the [disko examples](https://github.com/nix-community/disko/tree/master/example)
3. Copy and adapt the appropriate template for your needs
4. Replace or extend `bare-ext4.nix` with your custom configuration
5. The final disko configuration should be anonymous lambda (have `{storageDevice, swapSize, ...}:` in it) like the given `bare-ext4.nix`

This approach keeps the default template simple while allowing flexibility for different storage requirements.

## Feature Modules Layer

The `modules/features/` directory contains optional, reusable system capabilities:

### Workstation Features

- **environment.nix** - Shell, locale, and environment variables
- **programs.nix** - CLI programs and user applications
- **services.nix** - System services (SSH, NTP, logging, etc.)
- **security.nix** - Security settings, firewall etc. **networking.nix** - Advanced networking (VPN, DNS, proxy)
- **users.nix** - Workstation-specific user configurations
- **workstation.nix** - Aggregates all workstation modules

### Home Manager Features

- **decl.nix** - Home manager configuration declaration
- **home.nix** - User home environment setup
- **modules/git.nix** - Git configuration and credentials
- Manages user-specific dotfiles and configuration files declaratively

## Host Configuration Layer

The `modules/hosts/DESIRED_HOSTNAME/` directory contains machine-specific overrides:

- **default.nix** - Host-specific NixOS configuration
- Overrides and extends common and feature configurations
- Includes hardware-specific settings (drivers, kernel modules)
- Enables/disables features based on machine requirements
- Adds per-machine secrets or unique settings

## Final System Configuration

The aggregated result of all layers:

- All modules are recursively imported and merged
- Host-specific settings override feature settings
- Feature settings override common settings
- Produces the final, deployable NixOS configuration
- Can be built into a system closure or ISO installation media

## Data Flow Explanation

The data flow follows a **hierarchical inheritance model**:

1. Root flake.nix coordinates the overall structure
2. Template flake.nix (minimal) selects dependencies and structure
3. Common layer provides baseline configuration for all machines
4. Core NixOS modules establish foundation (networking, users, bootloader)
5. Disk configuration automates filesystem setup
6. Feature modules add optional capabilities (desktop, services, security)
7. Host configuration applies machine-specific customizations
8. Final configuration merges all layers in priority order

### Import Mechanism

Nucleus uses **import-tree** for recursive module imports, which:

- Automatically discovers and imports all `.nix` files in a directory tree
- Maintains clean separation of concerns
- Allows adding new modules without modifying parent configs
- Keeps the codebase scalable and maintainable

## Why This Model Works

1. **Modularity** - Each layer has a single responsibility
2. **Reusability** - Common features don't require duplication across machines
3. **Flexibility** - Hosts can selectively enable/disable features
4. **Maintainability** - Clear hierarchy makes debugging straightforward
5. **Scalability** - Can support multiple machines without exponential complexity
6. **Declarativity** - Entire system is described in Nix code, no imperative steps
