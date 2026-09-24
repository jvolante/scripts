{ lib, bash, coreutils, secretspec, self, stdenv, systemd, makeShellScript }:
makeShellScript {
  name = "ssh-askpass-secretspec";
  src = self + "/ssh-askpass-secretspec";
  propagatedBuildInputs = [ bash coreutils secretspec ] ++ lib.optionals stdenv.isLinux [ systemd ];
  meta = with lib; {
    description = "Resolve SSH password prompts with SecretSpec";
    license = licenses.gpl3;
    platforms = platforms.unix;
    mainProgram = "ssh-askpass-secretspec";
  };
}
