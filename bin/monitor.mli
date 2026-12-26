(** Checks every website periodically and remembers the results. *)

type t

val create :
  history:(Vigie.Target.t -> Vigie.History.t) -> Vigie.Target.t list -> t
(** [history] gives the checks made before the unikernel started. *)

val run :
  t ->
  interval:int ->
  check:(Vigie.Target.t -> Vigie.Check.t) ->
  save:((Vigie.Target.t * Vigie.History.t) list -> unit) ->
  unit
(** Never returns. Each website has its own task, so a slow one does not delay
    the others. [interval] is the pause between two checks, in seconds. [save]
    is called after each check. *)

val snapshot : t -> (Vigie.Target.t * Vigie.History.t) list
