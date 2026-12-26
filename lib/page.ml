open Tyxml.Html

let app_title = "vigie"
let up_emj = "✅"
let down_emj = "☹️"

let age ~now at =
  let seconds = Ptime.Span.to_float_s (Ptime.diff now at) in
  Printf.sprintf "%.0f s ago" (Float.max 0. seconds)

let state ~now history =
  match (History.last history, History.uptime history) with
  | Some check, Some uptime ->
      let details = Printf.sprintf "%.2f %% - %s" uptime (age ~now check.at) in
      let attributes, status =
        match check.outcome with
        | Up ->
            ( [],
              [ txt (Printf.sprintf "%s Up - %d ms" up_emj check.latency_ms) ]
            )
        | Down reason ->
            ( [ a_class [ "down" ] ],
              [
                txt (down_emj ^ " Down | ");
                span ~a:[ a_class [ "semibold" ] ] [ txt reason ];
              ] )
      in
      p [ span ~a:attributes status; txt (" - " ^ details) ]
  | _ -> p [ txt "Waiting for the first check" ]

let bar check =
  let color_class = if Check.is_up check then "up" else "down" in
  span ~a:[ a_class [ color_class ] ] [ txt "▮" ]

let site ~now ((target : Target.t), history) =
  li
    [
      a ~a:[ a_href target.url ] [ txt target.name ];
      state ~now history;
      p
        ~a:[ a_class [ "bars" ]; a_aria "hidden" [ "true" ] ]
        (List.rev_map bar (History.recent history));
    ]

let is_up (_, history) =
  Option.fold ~none:false ~some:Check.is_up (History.last history)

type count = { total : int; up : int }

let counts sites =
  { total = List.length sites; up = List.length (List.filter is_up sites) }

let heading sites =
  let { total; up } = counts sites in
  let count_text = Printf.sprintf "%d/%d" up total in
  let count_class =
    if 2 * up > total then "up" else if 2 * up = total then "medium" else "down"
  in
  h1
    [
      txt app_title;
      small [ txt " | " ];
      span ~a:[ a_class [ count_class ] ] [ txt count_text ];
      small [ txt " sites up" ];
    ]

let signature =
  footer
    ~a:[ a_class [ "signature" ] ]
    [
      txt "This website is implemented as an ";
      a
        ~a:
          [
            a_href "https://ocaml.org/tools/unikernel-target"; a_target "_blank";
          ]
        [ txt "OCaml unikernel" ];
      txt " - ";
      a
        ~a:[ a_href "https://github.com/khalidbelk"; a_target "_blank" ]
        [ b [ txt "@khalidbelk" ]; txt ", 2026" ];
    ]

let render ~now ~refresh sites =
  html
    ~a:[ a_lang "en" ]
    (head
       (title (txt app_title))
       [
         meta ~a:[ a_charset "utf-8" ] ();
         meta
           ~a:
             [
               a_name "viewport";
               a_content "width=device-width, initial-scale=1";
             ]
           ();
         meta
           ~a:[ a_http_equiv "refresh"; a_content (string_of_int refresh) ]
           ();
         style [ txt [%blob "style.css"] ];
       ])
    (body [ heading sites; ul (List.map (site ~now) sites); signature ])
