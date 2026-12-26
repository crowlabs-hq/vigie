type t = { recent : Check.t list; up : int; total : int }

let capacity = 75
let empty = { recent = []; up = 0; total = 0 }

let add check t =
  {
    recent = List.take capacity (check :: t.recent);
    up = (if Check.is_up check then t.up + 1 else t.up);
    total = t.total + 1;
  }

let recent t = t.recent
let last t = List.nth_opt t.recent 0

let uptime t =
  if t.total = 0 then None
  else Some (100. *. float_of_int t.up /. float_of_int t.total)

let jsont =
  Jsont.Object.map (fun recent up total -> { recent; up; total })
  |> Jsont.Object.mem "recent" (Jsont.list Check.jsont) ~enc:recent
  |> Jsont.Object.mem "up" Jsont.int ~enc:(fun t -> t.up)
  |> Jsont.Object.mem "total" Jsont.int ~enc:(fun t -> t.total)
  |> Jsont.Object.finish
