///|
// Shared error type for the CRDT library.
pub(all) suberror LoroError {
  InvalidPeerID
  InvalidContainer(String)
  DecodeError(String)
  EncodeError(String)
  MissingDependency(String)
  InternalError(String)
  Unsupported(String)
  StyleConfigMissing(String)
  FrontiersNotIncluded(ID)
  TreeNodeNotFound(TreeID)
  TreeParentNotFound(TreeID)
  UndoGroupAlreadyStarted
  UndoGroupNotStarted
  UndoWithDifferentPeerId(expected~ : PeerID, actual~ : PeerID)
} derive(Debug, Eq)

///|
/// Returns a diagnostic representation of this error.
///
/// Kept as an explicit method so callers that used the former `Show`-derived
/// method remain source-compatible after the migration to `Debug`.
pub fn LoroError::to_string(self : LoroError) -> String {
  "\{Repr(self)}"
}
