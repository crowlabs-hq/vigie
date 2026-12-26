(** Keeps the histories on a block device. The text of {!Vigie.Archive} starts
    at the first byte and ends at the first null byte. *)

val load : Mkernel.Block.t -> Vigie.Target.t -> Vigie.History.t
(** A zeroed device has no history.

    @raise Failure
      if the device contains something else, rather than overwriting it. *)

val save : Mkernel.Block.t -> (Vigie.Target.t * Vigie.History.t) list -> unit
(** Logs an error and writes nothing if the device is too small. *)
