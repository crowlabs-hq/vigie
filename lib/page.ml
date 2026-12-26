open Tyxml.Html

let css =
  {|:root { color-scheme: light dark; --up: rgb(51, 221, 68);--down: rgb(225, 35, 35) }
body { max-width: 40rem; margin: 3rem auto; padding: 0 1rem; font: 1rem/1.5 system-ui, sans-serif }
h1 { font-size: 1.25rem }
ul { padding: 0; list-style: none }
li { padding: 1rem 0; border-top: 1px solid }
a { color: inherit; font-weight: bold }
p { margin: 0; overflow-wrap: anywhere }
.semibold { font-weight: 600 }
.bars { font-family: monospace; letter-spacing: -.1em }
.up { color: var(--up) }
.down { color: var(--down) }|}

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
                txt (Printf.sprintf "%s %s" down_emj "Down | ");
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

let render ~now ~refresh sites =
  let up = List.length (List.filter is_up sites) in
  let heading = Printf.sprintf "vigie - %d/%d up" up (List.length sites) in
  html
    ~a:[ a_lang "en" ]
    (head
       (title (txt heading))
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
         style [ txt css ];
       ])
    (body [ h1 [ txt heading ]; ul (List.map (site ~now) sites) ])
