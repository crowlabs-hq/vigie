type outcome = Up | Down of string
type t = { at : Ptime.t; latency_ms : int; outcome : outcome }

let outcome_of_status code =
  if code >= 200 && code < 300 then Up else Down (Printf.sprintf "HTTP %d" code)

let is_up t = match t.outcome with Up -> true | Down _ -> false

let ptime_jsont =
  let dec seconds =
    Option.value ~default:Ptime.epoch (Ptime.of_float_s seconds)
  in
  Jsont.map ~dec ~enc:Ptime.to_float_s Jsont.number

let jsont =
  let make at latency_ms error =
    let outcome =
      match error with None -> Up | Some reason -> Down reason
    in
    { at; latency_ms; outcome }
  in
  let error t = match t.outcome with Up -> None | Down reason -> Some reason in
  Jsont.Object.map make
  |> Jsont.Object.mem "at" ptime_jsont ~enc:(fun t -> t.at)
  |> Jsont.Object.mem "latency_ms" Jsont.int ~enc:(fun t -> t.latency_ms)
  |> Jsont.Object.opt_mem "error" Jsont.string ~enc:error
  |> Jsont.Object.finish
