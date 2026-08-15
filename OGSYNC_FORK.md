# ogsync lomo fork

This branch is maintained for
[`k-ymmt/ogsync`](https://github.com/k-ymmt/ogsync) and is based on
[`Lampese/lomo`](https://github.com/Lampese/lomo) version `0.0.5`.

The published module declares `moonbitlang/async@0.16.1`, but does not import
or use it. This branch removes that stale dependency because it conflicts with
the async version required by `mizchi/bit` 0.46.4.

The fork also keeps deleted text elements as versioned tombstones and rebuilds
them from the operation log when importing snapshots. Upstream 0.0.5 physically
removes deleted elements, which loses the causal insertion anchor for concurrent
edits based on a shared pre-deletion version. Characters created by one insert
operation are ordered as a run so concurrent words do not become interleaved
character by character.

`ogsync_regression_test.mbt` contains minimal reproductions for the forked
behavior. The upstream implementation and these changes remain licensed under
MIT.
