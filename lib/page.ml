open Tyxml.Html

let app_title = "vigie"
let up_emj = "✅"
let down_emj = "☹️"

let to_mins_and_secs seconds =
  let mins = seconds / 60 in
  let remainding_secs = seconds mod 60 in
  (mins, remainding_secs)

let age ~now at =
  let seconds =
    int_of_float (Float.max 0. (Ptime.Span.to_float_s (Ptime.diff now at)))
  in
  let text =
    if seconds >= 60 then
      let mins, secs = to_mins_and_secs seconds in
      Printf.sprintf "%d min(s) %d s ago" mins secs
    else Printf.sprintf "%d s ago" seconds
  in
  span ~a:[ a_user_data "age" (string_of_int seconds) ] [ txt text ]

let state ~now history =
  match (History.last history, History.uptime history) with
  | Some check, Some uptime -> (
      let age = age ~now check.at in
      let line status =
        p [ status; txt (Printf.sprintf " - %.2f %% - " uptime); age ]
      in
      match check.outcome with
      | Up ->
          line (txt (Printf.sprintf "%s Up - %d ms" up_emj check.latency_ms))
      | Down reason ->
          div
            [
              line (span ~a:[ a_class [ "down" ] ] [ txt (down_emj ^ " Down") ]);
              p ~a:[ a_class [ "down"; "reason" ] ] [ txt reason ];
            ])
  | _ -> p [ txt "Waiting for the first check" ]

let bar check =
  let color_class = if Check.is_up check then "up" else "down" in
  span ~a:[ a_class [ color_class ] ] [ txt "▮" ]

let site ~now ((target : Target.t), history) =
  let site_title = a ~a:[ a_href target.url ] [ txt target.name ] in
  let bars =
    p
      ~a:[ a_class [ "bars" ]; a_aria "hidden" [ "true" ] ]
      (List.rev_map bar (History.recent history))
  in
  li [ site_title; state ~now history; bars ]

let is_up (_, history) =
  Option.fold ~none:false ~some:Check.is_up (History.last history)

type count = { total : int; up : int }

let counts sites =
  { total = List.length sites; up = List.length (List.filter is_up sites) }

let fmt_interval s =
  let mins, secs = to_mins_and_secs s in
  let text =
    match (mins, secs) with
    | 0, secs -> Printf.sprintf "%d s" secs
    | mins, 0 -> Printf.sprintf "%d min" mins
    | mins, secs -> Printf.sprintf "%d min %d s" mins secs
  in
  "Interval: " ^ text

let heading ~interval sites =
  let { total; up } = counts sites in
  let interval_txt = fmt_interval interval in
  let count_text = Printf.sprintf "%d/%d" up total in
  let count_class =
    if 2 * up > total then "up" else if 2 * up = total then "medium" else "down"
  in
  h1
    [
      span
        [
          txt app_title;
          small [ txt " | " ];
          span ~a:[ a_class [ count_class ] ] [ txt count_text ];
          small [ txt " sites up" ];
        ];
      span ~a:[ a_class [ "interval" ] ] [ txt interval_txt ];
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
         script (Unsafe.data [%blob "age.js"]);
       ])
    (body
       [
         heading ~interval:refresh sites;
         ul (List.map (site ~now) sites);
         signature;
       ])
