::  tests/pytz: zone lookups against known offsets. each zone parses on
::  first use, so these also check that the lazy load finds its file.
::
/<  test  /lib/test.hoon
/<  pytz  /lib/pytz.hoon
%-  run-tests:test
!>
|%
++  ny  ~(. zn:pytz 'America/New_York')
::  +test-names: the name list is whole and sorted
::
++  test-names
  |.  ^-  tang
  =/  names=(list @t)  zone-names:pytz
  ;:  weld
    (expect:test !>((gth (lent names) 500)))
    (expect:test !>(?=(^ (find ~['America/New_York'] names))))
    (expect-eq:test !>('Africa/Abidjan') !>(-.names))
  ==
::  +test-offset: new york is utc-4 in summer and utc-5 in winter
::
++  test-offset
  |.  ^-  tang
  ;:  weld
    (expect-eq:test !>(`[%.n ~h4]) !>((active-offset:ny ~2026.7.1)))
    (expect-eq:test !>(`[%.n ~h5]) !>((active-offset:ny ~2026.1.15)))
  ==
::  +test-fold: 01:30 on the day clocks fall back happens twice
::
++  test-fold
  |.  ^-  tang
  %+  expect-eq:test
    !>(~[~2026.11.1..05.30.00 ~2026.11.1..06.30.00])
  !>((tz-to-utc-list:ny ~2026.11.1..01.30.00))
--
