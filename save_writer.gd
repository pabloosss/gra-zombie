extends RefCounted

# One writer per world. Only immutable strings cross the thread boundary.
var thread=Thread.new()
var queued=""
var path=""
var failed=false

static func write_file(destination:String,payload:String)->bool:
	var tmp=destination+".tmp"
	var file=FileAccess.open(tmp,FileAccess.WRITE)
	if not file: return false
	file.store_string(payload)
	file.flush()
	var ok=file.get_error()==OK
	file.close()
	if not ok: return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(destination))==OK

func submit(destination:String,payload:String):
	path=destination
	queued=payload
	poll()

func poll():
	if thread.is_started():
		if thread.is_alive(): return
		failed=not thread.wait_to_finish()
	if not queued.is_empty():
		var snapshot=queued
		queued=""
		if thread.start(write_file.bind(path,snapshot))!=OK:
			failed=not write_file(path,snapshot)

func finish():
	if thread.is_started(): failed=not thread.wait_to_finish()
	if not queued.is_empty():
		failed=not write_file(path,queued)
		queued=""
	if failed: push_error("Nie udało się zapisać gry: "+path)
