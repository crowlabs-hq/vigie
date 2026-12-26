(** Sends HTTP requests to websites. *)

type t

val create :
  timeout:int ->
  authenticator:X509.Authenticator.t ->
  Mnet_happy_eyeballs.t ->
  t
(** [timeout] is in seconds and covers a whole check: DNS, TCP, TLS, redirects
    and body. *)

val check : t -> Vigie.Target.t -> Vigie.Check.t
(** Never raises because of the website: any failure is a [Down] outcome. *)
