{ pkgs ? import <nixpkgs> {}, }:

let packages = with pkgs; [ gcc typst uv ]; in

let shellHook =
	''
	function crun() {
		(g++ -fopenmp $1 && $(dirname "$1")/a.out);
	}
	''
	; in

pkgs.mkShell { inherit packages shellHook; }
