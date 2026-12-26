(** The result of one request to a website. *)

type outcome = Up | Down of string  (** Why the website is down. *)

type t = { at : Ptime.t; latency_ms : int; outcome : outcome }

val outcome_of_status : int -> outcome
(** Only 2xx statuses are [Up]. *)

val is_up : t -> bool
val jsont : t Jsont.t
