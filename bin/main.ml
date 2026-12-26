let rng =
  let initialize () =
    Mirage_crypto_rng_mkernel.initialize (module Mirage_crypto_rng.Fortuna)
  in
  Mkernel.(map initialize [])

let page monitor request _server (cli : Cli.t) =
  let open Vifu.Response.Syntax in
  let html =
    Vigie.Page.render ~now:(Mkernel.now ()) ~refresh:cli.interval
      (Monitor.snapshot monitor)
  in
  let* () = Vifu.Response.with_tyxml request html in
  Vifu.Response.respond `OK

let routes monitor =
  let open Vifu in
  [ Route.(get Uri.(rel /?? any) --> page monitor) ]

(* Happy eyeballs needs one set type for IPv4 and IPv6. *)
let getaddrinfo dns kind host =
  let lookup record to_seq wrap =
    Mnet_dns.getaddrinfo dns record host
    |> Result.map (fun (_ttl, ips) ->
        Ipaddr.Set.of_seq (Seq.map wrap (to_seq ips)))
  in
  match kind with
  | `A -> Ipaddr.(lookup Dns.Rr_map.A V4.Set.to_seq (fun ip -> V4 ip))
  | `AAAA -> Ipaddr.(lookup Dns.Rr_map.Aaaa V6.Set.to_seq (fun ip -> V6 ip))

let run _quiet stack nameservers (cli : Cli.t) =
  Mkernel.(run [ rng; stack; block "history" ])
  @@ fun _rng (_network, tcp, udp) disk () ->
  let _daemon, happy_eyeballs = Mnet_happy_eyeballs.create tcp in
  let dns =
    Mnet_dns.create ~nameservers (Mnet_dns.Transport.stack udp happy_eyeballs)
  in
  Mnet_happy_eyeballs.inject happy_eyeballs (getaddrinfo dns);
  let authenticator = Result.get_ok (Ca_certs_nss.authenticator ()) in
  let probe = Probe.create ~timeout:cli.timeout ~authenticator happy_eyeballs in
  let monitor = Monitor.create ~history:(Disk.load disk) cli.targets in
  let _watcher =
    Miou.async @@ fun () ->
    Monitor.run monitor ~interval:cli.interval ~check:(Probe.check probe)
      ~save:(Disk.save disk)
  in
  Vifu.run ~cfg:(Vifu.Config.v cli.port) tcp (routes monitor) cli

let () =
  let open Cmdliner in
  let term =
    Term.(
      const run $ Mnet_cli.setup_logs $ Mnet_cli.setup "service"
      $ Mnet_dns_cli.setup () $ Cli.term)
  in
  exit (Cmd.eval (Cmd.v (Cmd.info "vigie") term))
