open Vigie

type site = { target : Target.t; mutable history : History.t }
type t = site list

let create ~history targets =
  List.map (fun target -> { target; history = history target }) targets

let snapshot t = List.map (fun { target; history } -> (target, history)) t

let log_change site (check : Check.t) =
  let was_up = Option.map Check.is_up (History.last site.history) in
  if was_up <> Some (Check.is_up check) then
    match check.outcome with
    | Up -> Logs.app (fun m -> m "%s is up" site.target.name)
    | Down reason ->
        Logs.app (fun m -> m "%s is down: %s" site.target.name reason)

let rec watch ~interval ~check ~save site =
  let result = check site.target in
  log_change site result;
  site.history <- History.add result site.history;
  save ();
  Mkernel.sleep (interval * 1_000_000_000);
  watch ~interval ~check ~save site

let run t ~interval ~check ~save =
  let save () = save (snapshot t) in
  let start site = Miou.async (fun () -> watch ~interval ~check ~save site) in
  List.iter Miou.await_exn (List.map start t)
