(** A website to monitor. *)

type t = private { name : string; url : string }

val of_string : string -> (t, [> `Msg of string ]) result
(** [of_string "NAME=URL"] only accepts absolute [http] and [https] URLs. URLs
    with credentials are rejected, since the status page links to them. *)

val pp : Format.formatter -> t -> unit
(** Prints the format read by {!of_string}. *)
