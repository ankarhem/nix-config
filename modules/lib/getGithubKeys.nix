{ lib, ... }:
let
  fetchGithubKeys =
    { username, sha256 }:
    let
      authorizedKeysFile = builtins.fetchurl {
        url = "https://github.com/${username}.keys";
        inherit sha256;
      };
      keys = lib.splitString "\n" (builtins.readFile authorizedKeysFile);
    in
    builtins.filter (s: s != "") keys;
in
{
  config.flake.lib.getGithubKeys = fetchGithubKeys;

  # Keys allowed to log in as our users on every host: our GitHub keys, the
  # Herdr mobile app, and our ML-DSA key (GitHub can't host that type yet).
  config.flake.lib.authorizedKeys =
    fetchGithubKeys {
      username = "ankarhem";
      sha256 = "0wqcmrsff263md06nksm8zrgiyd53vh4gxyv5rqgbz9kdb0fb0zh";
    }
    ++ [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPn3Vi5Ctr8b7hT1a1+0lVKtGi65bPYzeck5EJ86jQLf herdr-mobile"
      "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAZMW/5eHom74Acy6hnN5HF9cut0RMVAQ3SXJytbtDBI1FUGQ5p/B48rZug4K7N+i7LHcb1Cl3uMKmGuhDkXVtFO2ZDbKnTu+Tnx96HcVfHKJfwWo+Z3Q9PRzL5lBJLoIamAvAd/c0p4zlkcKDMlTJIyrjhTSRqc48bSN9NwT6BB0jH3dtg39U08rew78FJrIL36rFVFA2NSz+0RDH9dfG8b46g8VuffnnlnKnpAcMR6Cj+xRmKO4z5tigzFQ/cRCPOTVND0DrdWi3eQUJGPC1tDOmlaYOU5vSdlDuvj9/oB7d0YMssL6GHGh59BrrQSMdAQZ+dmOQIJZkIFK/jq60/FqZJ0IEInQx4RFX0RfcDRzwC3S1B9S01dn0mwzRJZjGVD36a4a8+RJj5cvjqbEbqpIl6SngW34+aqqwWs0gFymWzonCXWAGFHn1eT/8hobs6EwWCQdjYQwzkhbpJmyaRU/egD0rdWqOhNmbVdPZ8UBB73DkGm163xWqmhXyGRWshbT2TNRgU7kFZVP/jY6QBKDBq6hxzi6RFRI7BJYaylo3xX9eeG0Ekg3ve3Qk8MSk4PfznBU+rkIMVM7XboKbCER85EJ0KqQkapUHCsuih0m4GeqZNgpHgmpmKDOoVSD3M0w6DMH3UQXx1u5qFuJvkk0GPMoQGwf4estvazxFiaaygLIRJEAwpmP3EQqaMBGjocQ6Dgy1/MITSZt7Yxf55AnNf7qAaljyY73Ouy4Omm57NpbVyi5qf5Ky3HYooerKarejRE58TBtrbKH2oRP0vRX++NJ4iJgNSQCtnb0iNEeXInXUEqBYfv6DwV804squ18iBq2iX9/zJnOAqu7RSTYU6fWfjFu1DOwJ5NB/wm3nOLgSR/LA6Gf3Sic02jxCdHSBESeO5y0teLOAJkFtNcIqdrPWjgGkluJbsjfALha6em3TfJJcnVhZ89WUXSV74ZLwbxiixh2sfD6u2E4BbT2rt7qNad8byBPajr3AdA0AAaFfJoPTGUE0/VCimWaecmLG9SArt79kRFlR8zLgWkjuMm0OWKTpF+NFLlv2SV70cmHx1v6hedPS5I+hI1Oo7jN55TDIn3j5/2sniLkD+CVebdwkhGQIfdRxEaQ5egXqKCsw+Nco1P4TGDVk472uSmxqyjQ76gFyi8EA+aNrBHlOtfjJijtUZnDxQb21xWqyN8Sl+G9DdQgr+yxSZuVjQTg6kirnJHDPiWbiPQmRSPfXWgbmLqS5yxzzT7DOKz0bY7LFKMpbvqYFD4lZVwz99+eIuq1V93R2L2q8JVIDS5wr8Ew8wf4Uc3eqHJgXf1iBy/sagIay8ZOg4CFL6jjAbRCoapF09T3sCEiqJpOv4Y+FXX5K7BFH+A91ZRLWn0HGLLnZ7ljgFIhAkqmTC7ImssXOr3pd1flXyXrsRscEs3m6avDnjEY6WVO8QAl+CgtPXm8T56m8W8gfZGtztTVQY5dOn55QXn8RwUFS0lxhHYzpu0Atfdotv7PVU335/NgF9RIe4GuhwK5dmaAMlenFuk4QvCSajFrcpMAc0Gn8/bhfCojs5bGlPFJ99jxiQP0f2GAvntoiTEwfsN2uDZpeUqFkPmGhCEzLMY2jpL0WhLdmYZLSjtMkGRtKF0V1ZTSnXgMuUiH1bQo3SNK/XoN2sLIGmxnxJS1M4sE1KL0YGS4DFPZ2di2k8EsL8EtKcAhKUD0tLQxT4gtVexSxzJmvpBKPjbv6uXmCys+gEArMPtdZ/FlbVBZMVy92OsY1e0ljJxPrVh35N0iM9WX201bPV ankarhem@mbp"
    ];
}
