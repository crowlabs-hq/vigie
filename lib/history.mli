(** The checks of one website.

    Memory use is constant: only the last {!capacity} checks are kept, older
    ones only count towards {!uptime}. *)

type t

val capacity : int
val empty : t
val add : Check.t -> t -> t

val recent : t -> Check.t list
(** At most {!capacity} checks, newest first. *)

val last : t -> Check.t option

val uptime : t -> float option
(** Percentage of successful checks, [None] before the first check. *)

val jsont : t Jsont.t
