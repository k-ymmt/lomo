///|
fn[T] ogsync_expect_ok(
  result : Result[T, @types.LoroError],
  label : String,
) -> T raise {
  match result {
    Ok(value) => value
    Err(err) => fail("\{label}: \{Repr(err)}")
  }
}

///|
fn ogsync_text(doc : LoroDoc, name : String) -> String raise {
  ogsync_expect_ok(doc.text_to_string(doc.get_text(name)), "read text")
}

///|
test "concurrent multi-character inserts remain contiguous" {
  let seed = LoroDoc::new()
  seed.set_peer_id(1)
  let seed_text = seed.get_text("text")
  ogsync_expect_ok(seed.text_insert(seed_text, 0, "base"), "insert baseline")
  let baseline = ogsync_expect_ok(
    seed.export_loro_snapshot(),
    "export baseline",
  )

  let local_doc = LoroDoc::new()
  local_doc.set_peer_id(2)
  ogsync_expect_ok(local_doc.import_bytes(baseline), "import local baseline")
  let local_text = local_doc.get_text("text")
  ogsync_expect_ok(
    local_doc.text_insert(local_text, 4, " LOCAL"),
    "local insert",
  )
  let local_updates = ogsync_expect_ok(
    local_doc.export_updates(),
    "export local",
  )

  let remote = LoroDoc::new()
  remote.set_peer_id(3)
  ogsync_expect_ok(remote.import_bytes(baseline), "import remote baseline")
  let remote_text = remote.get_text("text")
  ogsync_expect_ok(
    remote.text_insert(remote_text, 4, " REMOTE"),
    "remote insert",
  )
  let remote_updates = ogsync_expect_ok(
    remote.export_updates(),
    "export remote",
  )

  ogsync_expect_ok(local_doc.import_updates(remote_updates), "merge remote")
  ogsync_expect_ok(remote.import_updates(local_updates), "merge local")
  let local_value = ogsync_text(local_doc, "text")
  let remote_value = ogsync_text(remote, "text")
  assert_eq(local_value, remote_value)
  assert_true(local_value.contains(" LOCAL"))
  assert_true(local_value.contains(" REMOTE"))
}

///|
test "snapshot preserves deleted anchors for later concurrent inserts" {
  let seed = LoroDoc::new()
  seed.set_peer_id(1)
  let seed_text = seed.get_text("text")
  ogsync_expect_ok(seed.text_insert(seed_text, 0, "abc"), "insert baseline")
  let baseline = ogsync_expect_ok(
    seed.export_loro_snapshot(),
    "export baseline",
  )

  let inserter = LoroDoc::new()
  inserter.set_peer_id(2)
  ogsync_expect_ok(inserter.import_bytes(baseline), "import insert baseline")
  let insert_text = inserter.get_text("text")
  ogsync_expect_ok(inserter.text_insert(insert_text, 2, "X"), "insert X")
  let insert_updates = ogsync_expect_ok(
    inserter.export_updates(),
    "export insert updates",
  )

  let deleter = LoroDoc::new()
  deleter.set_peer_id(3)
  ogsync_expect_ok(deleter.import_bytes(baseline), "import delete baseline")
  let delete_text = deleter.get_text("text")
  ogsync_expect_ok(deleter.text_delete(delete_text, 1, 1), "delete b")
  let compacted = ogsync_expect_ok(
    deleter.export_loro_snapshot(),
    "export compacted snapshot",
  )

  let merged = LoroDoc::new()
  merged.set_peer_id(4)
  ogsync_expect_ok(merged.import_bytes(compacted), "import compacted snapshot")
  ogsync_expect_ok(
    merged.import_updates(insert_updates),
    "merge concurrent insert",
  )
  assert_eq(ogsync_text(merged, "text"), "aXc")
}
