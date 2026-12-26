open Cmdliner

type t = {
  targets : Vigie.Target.t list;
  interval : int;
  timeout : int;
  port : int;
}

let targets =
  let target = Arg.conv (Vigie.Target.of_string, Vigie.Target.pp) in
  let doc =
    "Website to monitor. This option can be reused for multiple websites."
  in
  Arg.(
    non_empty & opt_all target [] & info [ "s"; "site" ] ~doc ~docv:"NAME=URL")

let positive =
  let parse str =
    match int_of_string_opt str with
    | Some n when n > 0 -> Ok n
    | _ -> Error (`Msg (Printf.sprintf "%S is not a positive integer" str))
  in
  Arg.conv (parse, Format.pp_print_int)

let interval =
  let doc = "Pause between two checks of a website." in
  Arg.(value & opt positive 60 & info [ "interval" ] ~doc ~docv:"SECONDS")

let timeout =
  let doc = "Time after which a website that does not answer is down." in
  Arg.(value & opt positive 10 & info [ "timeout" ] ~doc ~docv:"SECONDS")

let port =
  let doc = "HTTP port of the status page." in
  Arg.(value & opt positive 80 & info [ "p"; "port" ] ~doc ~docv:"PORT")

let term =
  let make targets interval timeout port =
    { targets; interval; timeout; port }
  in
  Term.(const make $ targets $ interval $ timeout $ port)
