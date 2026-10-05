{ lib, bash, coreutils, gawk, gnugrep, gnused, jq, self, makeShellScript }:
makeShellScript {
  name = "search-header";
  src  = self + "/search-header";
  propagatedBuildInputs = [ bash coreutils gawk gnugrep gnused jq ];
  meta = with lib; {
    description = "Find a header file in include paths extracted from compile_commands.json";
    license = licenses.gpl3;
  };
}
