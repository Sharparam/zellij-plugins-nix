# zellij-plugins-nix

[Zellij][] plugins packaged for Nix.

## Usage

### Add the flake as an input

```nix
inputs.zellij-plugins = {
  url = "github:Sharparam/zellij-plugins-nix";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

### Add the overlay

```nix
nixpkgs.overlays = [ inputs.zellij-plugins.overlays.default ];
```

### Add plugins to your Zellij configuration

```nix
programs.zellij = {
  settings = {
    plugins = {
      autolock = {
        _props = {
          location = "file:${pkgs.zellij-autolock}/bin/zellij-autolock.wasm";
        };
      };
    };
  };
};
```

## TODO

- Make it easier to use/consume plugins

## License

Copyright © 2026 by [Adam Hellberg][sharparam].

This Source Code Form is subject to the terms of the Mozilla Public
License, v. 2.0. If a copy of the MPL was not distributed with this
file, You can obtain one at https://mozilla.org/MPL/2.0/.

Note that the license only applies to the code in this repo.
Plugins may have their own licenses.

[zellij]: https://zellij.dev/
[sharparam]: https://github.com/Sharparam
