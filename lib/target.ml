type t = { name : string; url : string }

let error fmt = Format.kasprintf (fun msg -> Error (`Msg msg)) fmt

let check_url url =
  let uri = Uri.of_string url in
  match (Uri.scheme uri, Uri.host uri, Uri.userinfo uri) with
  | _, _, Some _ -> error "%S must not contain credentials" url
  | Some ("http" | "https"), Some host, None when host <> "" -> Ok ()
  | _ -> error "%S is not an absolute http(s) URL" url

let of_string str =
  match String.index_opt str '=' with
  | None | Some 0 -> error "%S does not follow the NAME=URL format" str
  | Some i ->
      let name = String.sub str 0 i in
      let url = String.sub str (i + 1) (String.length str - i - 1) in
      Result.map (fun () -> { name; url }) (check_url url)

let pp ppf t = Format.fprintf ppf "%s=%s" t.name t.url
