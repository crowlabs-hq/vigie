(** The status page: plain HTML, no JavaScript. *)

val render :
  now:Ptime.t -> refresh:int -> (Target.t * History.t) list -> Tyxml.Html.doc
(** [refresh] is the number of seconds between two reloads by the browser. *)
