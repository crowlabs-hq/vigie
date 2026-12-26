(** Text format of the histories saved on disk. *)

val to_string : (Target.t * History.t) list -> string
(** Histories are indexed by URL, so a website can be renamed. The result never
    contains a null byte. *)

val of_string : string -> (Target.t -> History.t, string) result
(** The returned function gives {!History.empty} for an unknown website. *)
