{ lib, bash, coreutils, gh, jq, self, makeShellScript }:
makeShellScript {
  name = "my-prs";
  src = self + "/my-prs";
  propagatedBuildInputs = [ bash coreutils gh jq ];
  meta = with lib; {
    description = "Display pull requests authored or merged by the current user";
    license = licenses.gpl3;
  };
}
