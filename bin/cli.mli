(** Command-line options of the unikernel, network options excluded. *)

type t = {
  targets : Vigie.Target.t list;  (** Never empty. *)
  interval : int;  (** In seconds, positive. *)
  timeout : int;  (** In seconds, positive. *)
  port : int;
}

val term : t Cmdliner.Term.t
