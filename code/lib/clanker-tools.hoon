::  lib/clanker-tools: the tool bundles a clanker is built with.
::
::  A clanker does not seed its own tools. Whoever builds it -- the
::  collection for a top-level clanker, the parent for a nested one -- puts
::  /tools into its namespace from one of these bundles. The clanker's
::  on-load only preserves what it was built with.
::
/<  nex-tools  /lib/tools.hoon
/&  bundle         /lib/clanker-bundle/
/&  kernel-bundle  /lib/clanker-kernel-bundle/
/&  repo-bundle    /lib/clanker-repo-bundle/
/&  build-bundle   /lib/clanker-build-bundle/
/&  trip-bundle    /lib/clanker-trip-bundle/
|%
::  +tools-bole: the tools nexus, seeded from the default bundle and, on top
::  of it, the one the builder names: "kernel" the grubbery self-editing
::  tools, "repo" the git-checkout tools, "build" those plus the ones that
::  write the checkout and drive its lane, "trip" the itinerary tools.
::
++  tools-bole
  |=  which=@t
  ^-  bole:tarball
  =/  base=bole:tarball  (seed-tools:nex-tools bundle)
  ?:  =('kernel' which)
    (merge-boles:nex-tools base (seed-tools:nex-tools kernel-bundle))
  ?:  =('repo' which)
    (merge-boles:nex-tools base (seed-tools:nex-tools repo-bundle))
  ?:  =('build' which)
    %+  merge-boles:nex-tools
      (merge-boles:nex-tools base (seed-tools:nex-tools repo-bundle))
    (seed-tools:nex-tools build-bundle)
  ?:  =('trip' which)
    (merge-boles:nex-tools base (seed-tools:nex-tools trip-bundle))
  base
--
