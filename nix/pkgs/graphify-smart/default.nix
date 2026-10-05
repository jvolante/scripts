{ lib, bash, coreutils, git, gnugrep, jq, which, self, makeShellScript }:
makeShellScript {
  name = "graphify-smart";
  src  = self + "/graphify-smart";
  propagatedBuildInputs = [ bash coreutils git gnugrep jq which ];
  meta = with lib; {
    description = "Staleness-aware wrapper for graphify graph queries and updates";
    license = licenses.gpl3;
  };
}
