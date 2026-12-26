module Url_map = Map.Make (String)

let jsont = Jsont.Object.as_string_map History.jsont

let to_string sites =
  let histories =
    List.map (fun ((target : Target.t), history) -> (target.url, history)) sites
    |> Url_map.of_list
  in
  Result.get_ok (Jsont_bytesrw.encode_string jsont histories)

let of_string str =
  Jsont_bytesrw.decode_string jsont str
  |> Result.map (fun histories (target : Target.t) ->
      Option.value ~default:History.empty
        (Url_map.find_opt target.url histories))
