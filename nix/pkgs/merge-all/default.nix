{ lib, bash, coreutils, gawk, gh, self, makeShellScript }:
makeShellScript {
  name = "merge-all";
  src  = self + "/merge-all";
  propagatedBuildInputs = [ bash coreutils gawk gh ];
  meta = with lib; {
    description = "Merge all mergeable open pull requests across authenticated hosts";
    license = licenses.gpl3;
  };
}
