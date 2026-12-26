module Block = Mkernel.Block

let read_sectors disk =
  let sector_size = Block.sector_size disk in
  let sector = Bstr.create sector_size in
  let read i =
    Block.atomic_read disk ~src_off:(i * sector_size) sector;
    Bstr.to_string sector
  in
  Seq.init (Block.length disk / sector_size) read

let is_null = Char.equal '\000'

let load disk =
  let sectors = read_sectors disk in
  if Seq.for_all (String.for_all is_null) sectors then
    Fun.const Vigie.History.empty
  else
    let text =
      Seq.concat_map String.to_seq sectors
      |> Seq.take_while (Fun.negate is_null)
      |> String.of_seq
    in
    match Vigie.Archive.of_string text with
    | Ok history -> history
    | Error msg -> failwith ("The disk does not contain a history: " ^ msg)

(* Writes are atomic for the scheduler, so two saves cannot be interleaved. *)
let save disk sites =
  let text = Vigie.Archive.to_string sites in
  let sector_size = Block.sector_size disk in
  let sectors = (String.length text / sector_size) + 1 in
  let size = sectors * sector_size in
  if size > Block.length disk then
    Logs.err (fun m -> m "The disk is too small, it needs %d bytes" size)
  else
    let padding = String.make (size - String.length text) '\000' in
    let data = Bstr.of_string (text ^ padding) in
    for i = 0 to sectors - 1 do
      let offset = i * sector_size in
      Block.atomic_write disk ~src_off:offset ~dst_off:offset data
    done
