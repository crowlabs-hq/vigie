open Vigie

type t = {
  timeout : int;
  authenticator : X509.Authenticator.t;
  happy_eyeballs : Mnet_happy_eyeballs.t;
}

exception Timeout

let create ~timeout ~authenticator happy_eyeballs =
  { timeout; authenticator; happy_eyeballs }

let with_timeout seconds fn =
  let timer () =
    Mkernel.sleep (seconds * 1_000_000_000);
    raise Timeout
  in
  Miou.await_first [ Miou.async timer; Miou.async fn ]

let request t (target : Target.t) () =
  Mhttp_client.request
    ~config:(`HTTP_1_1 H1.Config.default)
    ~authenticator:t.authenticator
    ~headers:[ ("user-agent", "vigie") ]
    ~max_redirect:10 ~happy_eyeballs:t.happy_eyeballs
    ~fn:(fun _meta _request _response () _chunk -> ())
    ~uri:target.url ()

(* Errors can quote the website, but the saved history must be valid UTF-8. *)
let printable = String.map (function ' ' .. '~' as c -> c | _ -> '?')

let outcome t target : Check.outcome =
  match with_timeout t.timeout (request t target) with
  | Ok (Ok (response, ())) ->
      Check.outcome_of_status (Mhttp_client.Status.to_code response.status)
  | Ok (Error err) ->
      Down (printable (Format.asprintf "%a" Mhttp_client.pp_error err))
  | Error Timeout -> Down (Printf.sprintf "no answer within %d s" t.timeout)
  | Error exn -> Down (printable (Printexc.to_string exn))

let check t target : Check.t =
  let start = Mkernel.clock_monotonic () in
  let outcome = outcome t target in
  let latency_ms = (Mkernel.clock_monotonic () - start) / 1_000_000 in
  { at = Mkernel.now (); latency_ms; outcome }
