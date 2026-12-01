define internal i32 @__net_tcp_connect(ptr %host, i32 %port) {
entry:
  %pbuf = alloca [16 x i8]
  call i32 (ptr, i64, ptr, ...) @snprintf(ptr %pbuf, i64 16, ptr @.sc_d, i32 %port)
  %hints = alloca [48 x i8]
  call void @llvm.memset.p0.i64(ptr %hints, i8 0, i64 48, i1 false)
  %hf = getelementptr inbounds i8, ptr %hints, i64 4
  store i32 2, ptr %hf
  %hs = getelementptr inbounds i8, ptr %hints, i64 8
  store i32 1, ptr %hs
  %res_ptr = alloca ptr
  store ptr null, ptr %res_ptr
  %gai = call i32 @getaddrinfo(ptr %host, ptr %pbuf, ptr %hints, ptr %res_ptr)
  %gok = icmp eq i32 %gai, 0
  br i1 %gok, label %try_conn, label %fail_ret
try_conn:
  %res = load ptr, ptr %res_ptr
  %isnull = icmp eq ptr %res, null
  br i1 %isnull, label %fail_ret, label %do_sock
do_sock:
  %fp = getelementptr inbounds i8, ptr %res, i64 4
  %fam = load i32, ptr %fp
  %sp = getelementptr inbounds i8, ptr %res, i64 8
  %st = load i32, ptr %sp
  %lp = getelementptr inbounds i8, ptr %res, i64 16
  %alen = load i32, ptr %lp
  %ap = getelementptr inbounds i8, ptr %res, i64 24
  %addr = load ptr, ptr %ap
  %fd = call i32 @socket(i32 %fam, i32 %st, i32 0)
  %sok = icmp sge i32 %fd, 0
  br i1 %sok, label %do_conn, label %fail_free
do_conn:
  %crc = call i32 @connect(i32 %fd, ptr %addr, i32 %alen)
  call void @freeaddrinfo(ptr %res)
  %cok = icmp eq i32 %crc, 0
  br i1 %cok, label %ok_ret, label %fail_close
ok_ret:
  ret i32 %fd
fail_close:
  call i32 @close(i32 %fd)
  ret i32 -1
fail_free:
  call void @freeaddrinfo(ptr %res)
  ret i32 -1
fail_ret:
  ret i32 -1
}

define internal i32 @__net_tcp_listen(i32 %port) {
entry:
  %fd = call i32 @socket(i32 2, i32 1, i32 0)
  %sok = icmp sge i32 %fd, 0
  br i1 %sok, label %do_opt, label %fail
do_opt:
  %opt = alloca i32
  store i32 1, ptr %opt
  call i32 @setsockopt(i32 %fd, i32 1, i32 2, ptr %opt, i32 4)
  %sa = alloca [16 x i8]
  call void @llvm.memset.p0.i64(ptr %sa, i8 0, i64 16, i1 false)
  store i16 2, ptr %sa
  %p16 = trunc i32 %port to i16
  %hp = call i16 @htons(i16 %p16)
  %sp = getelementptr inbounds i8, ptr %sa, i64 2
  store i16 %hp, ptr %sp
  %brc = call i32 @bind(i32 %fd, ptr %sa, i32 16)
  %bok = icmp eq i32 %brc, 0
  br i1 %bok, label %do_listen, label %fail_close
do_listen:
  %lrc = call i32 @listen(i32 %fd, i32 128)
  %lok = icmp eq i32 %lrc, 0
  br i1 %lok, label %ok, label %fail_close
ok:
  ret i32 %fd
fail_close:
  call i32 @close(i32 %fd)
  ret i32 -1
fail:
  ret i32 -1
}

define internal i32 @__net_tcp_accept(i32 %sfd) {
  %cfd = call i32 @accept(i32 %sfd, ptr null, ptr null)
  ret i32 %cfd
}

define internal i64 @__net_tcp_send(i32 %fd, ptr %msg) {
  %ln = call i64 @strlen(ptr %msg)
  %sn = call i64 @send(i32 %fd, ptr %msg, i64 %ln, i32 0)
  ret i64 %sn
}

define internal ptr @__net_tcp_recv(i32 %fd, i64 %max_b) {
  %tot = add i64 %max_b, 1
  %buf = call ptr @malloc(i64 %tot)
  %n = call i64 @recv(i32 %fd, ptr %buf, i64 %max_b, i32 0)
  %ok = icmp sgt i64 %n, 0
  %rlen = select i1 %ok, i64 %n, i64 0
  %ep = getelementptr inbounds i8, ptr %buf, i64 %rlen
  store i8 0, ptr %ep
  ret ptr %buf
}

define internal void @__net_tcp_close(i32 %fd) {
  call i32 @close(i32 %fd)
  ret void
}

define internal i32 @__net_parse_url(ptr %url, ptr %host_out, ptr %port_out, ptr %path_out) {
entry:
  %c0 = load i8, ptr %url
  %c4 = getelementptr inbounds i8, ptr %url, i64 4
  %v4 = load i8, ptr %c4
  %c5 = getelementptr inbounds i8, ptr %url, i64 5
  %v5 = load i8, ptr %c5
  %c6 = getelementptr inbounds i8, ptr %url, i64 6
  %v6 = load i8, ptr %c6
  %c7 = getelementptr inbounds i8, ptr %url, i64 7
  %v7 = load i8, ptr %c7
  %ish = icmp eq i8 %c0, 104
  ; https:// (v4=='s' 115, v5==':' 58, v6=='/' 47, v7=='/' 47)
  %is_s = icmp eq i8 %v4, 115
  %is_c5 = icmp eq i8 %v5, 58
  %is_sl6 = icmp eq i8 %v6, 47
  %is_sl7 = icmp eq i8 %v7, 47
  %hs1 = and i1 %ish, %is_s
  %hs2 = and i1 %is_c5, %is_sl6
  %hs3 = and i1 %hs1, %hs2
  %is_https = and i1 %hs3, %is_sl7
  br i1 %is_https, label %set_https, label %chk_http
set_https:
  store i32 443, ptr %port_out
  br label %hloop_prep
chk_http:
  %is_c4 = icmp eq i8 %v4, 58
  %a0 = and i1 %ish, %is_c4
  %a1 = and i1 %is_sl6, %is_sl6
  %is_sl5 = icmp eq i8 %v5, 47
  %a2 = and i1 %is_sl5, %is_sl6
  %is_http = and i1 %a0, %a2
  %start_h = select i1 %is_http, i64 7, i64 0
  store i32 80, ptr %port_out
  br label %hloop_prep
hloop_prep:
  %start0 = phi i64 [ 8, %set_https ], [ %start_h, %chk_http ]
  %tls_flag = phi i32 [ 1, %set_https ], [ 0, %chk_http ]
  br label %hloop
hloop:
  %ui = phi i64 [ %start0, %hloop_prep ], [ %uni, %hnext ]
  %hi = phi i64 [ 0, %hloop_prep ], [ %hni, %hnext ]
  %up = getelementptr inbounds i8, ptr %url, i64 %ui
  %ch = load i8, ptr %up
  %is0 = icmp eq i8 %ch, 0
  %iscol = icmp eq i8 %ch, 58
  %issl = icmp eq i8 %ch, 47
  %e1 = or i1 %is0, %iscol
  %endh = or i1 %e1, %issl
  br i1 %endh, label %hend, label %hnext
hnext:
  %hp = getelementptr inbounds i8, ptr %host_out, i64 %hi
  store i8 %ch, ptr %hp
  %uni = add i64 %ui, 1
  %hni = add i64 %hi, 1
  br label %hloop
hend:
  %hp0 = getelementptr inbounds i8, ptr %host_out, i64 %hi
  store i8 0, ptr %hp0
  br i1 %iscol, label %pstart, label %chk_path
pstart:
  %ui_p = add i64 %ui, 1
  br label %ploop
ploop:
  %pi = phi i64 [ %ui_p, %pstart ], [ %pni, %pnext ]
  %pval = phi i32 [ 0, %pstart ], [ %npval, %pnext ]
  %pp = getelementptr inbounds i8, ptr %url, i64 %pi
  %pc = load i8, ptr %pp
  %ge0 = icmp uge i8 %pc, 48
  %le9 = icmp ule i8 %pc, 57
  %dig = and i1 %ge0, %le9
  br i1 %dig, label %pnext, label %pend
pnext:
  %d8 = sub i8 %pc, 48
  %d32 = zext i8 %d8 to i32
  %p10 = mul i32 %pval, 10
  %npval = add i32 %p10, %d32
  %pni = add i64 %pi, 1
  br label %ploop
pend:
  store i32 %pval, ptr %port_out
  br label %chk_path
chk_path:
  %cur_i = phi i64 [ %ui, %hend ], [ %pi, %pend ]
  %cp0 = getelementptr inbounds i8, ptr %url, i64 %cur_i
  %cc0 = load i8, ptr %cp0
  %has_sl = icmp eq i8 %cc0, 47
  br i1 %has_sl, label %cp_path, label %def_path
def_path:
  store i8 47, ptr %path_out
  %p1 = getelementptr inbounds i8, ptr %path_out, i64 1
  store i8 0, ptr %p1
  ret i32 %tls_flag
cp_path:
  %src_p = getelementptr inbounds i8, ptr %url, i64 %cur_i
  %plen = call i64 @strlen(ptr %src_p)
  %plen1 = add i64 %plen, 1
  call ptr @memcpy(ptr %path_out, ptr %src_p, i64 %plen1)
  ret i32 %tls_flag
}

define internal i32 @__net_ensure_ssl() {
entry:
  %cur = load ptr, ptr @__ssl_handle
  %ok = icmp ne ptr %cur, null
  br i1 %ok, label %ready, label %load_lib
load_lib:
  %h1 = call ptr @dlopen(ptr @.str_libssl3, i32 1)
  %ok1 = icmp ne ptr %h1, null
  br i1 %ok1, label %init_syms, label %try_alt
try_alt:
  %h2 = call ptr @dlopen(ptr @.str_libssl, i32 1)
  %ok2 = icmp ne ptr %h2, null
  br i1 %ok2, label %init_syms, label %fail
init_syms:
  %h = phi ptr [ %h1, %load_lib ], [ %h2, %try_alt ]
  store ptr %h, ptr @__ssl_handle
  %f1 = call ptr @dlsym(ptr %h, ptr @.str_tls_meth)
  store ptr %f1, ptr @__fn_tls_method
  %f2 = call ptr @dlsym(ptr %h, ptr @.str_ctx_new)
  store ptr %f2, ptr @__fn_ctx_new
  %f3 = call ptr @dlsym(ptr %h, ptr @.str_ssl_new)
  store ptr %f3, ptr @__fn_ssl_new
  %f4 = call ptr @dlsym(ptr %h, ptr @.str_ssl_fd)
  store ptr %f4, ptr @__fn_ssl_fd
  %f5 = call ptr @dlsym(ptr %h, ptr @.str_ssl_ctrl)
  store ptr %f5, ptr @__fn_ssl_ctrl
  %f6 = call ptr @dlsym(ptr %h, ptr @.str_ssl_conn)
  store ptr %f6, ptr @__fn_ssl_conn
  %f7 = call ptr @dlsym(ptr %h, ptr @.str_ssl_wr)
  store ptr %f7, ptr @__fn_ssl_wr
  %f8 = call ptr @dlsym(ptr %h, ptr @.str_ssl_rd)
  store ptr %f8, ptr @__fn_ssl_rd
  %f9 = call ptr @dlsym(ptr %h, ptr @.str_ssl_free)
  store ptr %f9, ptr @__fn_ssl_free
  %f10 = call ptr @dlsym(ptr %h, ptr @.str_ctx_free)
  store ptr %f10, ptr @__fn_ctx_free
  ret i32 1
ready:
  ret i32 1
fail:
  ret i32 0
}

define internal i32 @__net_parse_status(ptr %resp) {
entry:
  br label %lp
lp:
  %i = phi i64 [ 0, %entry ], [ %ni, %next ]
  %p = getelementptr inbounds i8, ptr %resp, i64 %i
  %c = load i8, ptr %p
  %is0 = icmp eq i8 %c, 0
  %isnl = icmp eq i8 %c, 10
  %stop = or i1 %is0, %isnl
  br i1 %stop, label %fail, label %chk
chk:
  %issp = icmp eq i8 %c, 32
  br i1 %issp, label %num_start, label %next
next:
  %ni = add i64 %i, 1
  br label %lp
num_start:
  %si = add i64 %i, 1
  %sp = getelementptr inbounds i8, ptr %resp, i64 %si
  %code = call i32 @atoi(ptr %sp)
  ret i32 %code
fail:
  ret i32 0
}

define internal ptr @__net_strip_headers(ptr %resp) {
entry:
  br label %lp
lp:
  %i = phi i64 [ 0, %entry ], [ %ni, %next ]
  %p0 = getelementptr inbounds i8, ptr %resp, i64 %i
  %c0 = load i8, ptr %p0
  %is0 = icmp eq i8 %c0, 0
  br i1 %is0, label %not_found, label %chk
chk:
  %isr0 = icmp eq i8 %c0, 13
  br i1 %isr0, label %chk2, label %next
chk2:
  %i1 = add i64 %i, 1
  %p1 = getelementptr inbounds i8, ptr %resp, i64 %i1
  %c1 = load i8, ptr %p1
  %i2 = add i64 %i, 2
  %p2 = getelementptr inbounds i8, ptr %resp, i64 %i2
  %c2 = load i8, ptr %p2
  %i3 = add i64 %i, 3
  %p3 = getelementptr inbounds i8, ptr %resp, i64 %i3
  %c3 = load i8, ptr %p3
  %ok1 = icmp eq i8 %c1, 10
  %ok2 = icmp eq i8 %c2, 13
  %ok3 = icmp eq i8 %c3, 10
  %a12 = and i1 %ok1, %ok2
  %all = and i1 %a12, %ok3
  br i1 %all, label %found, label %next
next:
  %ni = add i64 %i, 1
  br label %lp
found:
  store i8 0, ptr %p0
  %bi = add i64 %i, 4
  %bp = getelementptr inbounds i8, ptr %resp, i64 %bi
  ret ptr %bp
not_found:
  ret ptr %resp
}

define internal %__HttpResp @__net_http_request(ptr %method, ptr %url, ptr %hdrs, ptr %body) {
entry:
  %host = alloca [256 x i8]
  %port = alloca i32
  %path = alloca [1024 x i8]
  %is_tls = call i32 @__net_parse_url(ptr %url, ptr %host, ptr %port, ptr %path)
  %pv = load i32, ptr %port
  %fd = call i32 @__net_tcp_connect(ptr %host, i32 %pv)
  %ok = icmp sge i32 %fd, 0
  br i1 %ok, label %build_req, label %fail
build_req:
  %blen = call i64 @strlen(ptr %body)
  %hlen = call i64 @strlen(ptr %hdrs)
  %rsize = add i64 %blen, %hlen
  %rtot = add i64 %rsize, 2048
  %req = call ptr @malloc(i64 %rtot)
  %has_body = icmp sgt i64 %blen, 0
  br i1 %has_body, label %fmt_with_body, label %fmt_no_body
fmt_with_body:
  call i32 (ptr, i64, ptr, ...) @snprintf(ptr %req, i64 %rtot, ptr @.fmt_http_req_b, ptr %method, ptr %path, ptr %host, ptr %hdrs, i64 %blen, ptr %body)
  br label %send_phase
fmt_no_body:
  call i32 (ptr, i64, ptr, ...) @snprintf(ptr %req, i64 %rtot, ptr @.fmt_http_req, ptr %method, ptr %path, ptr %host, ptr %hdrs)
  br label %send_phase
send_phase:
  %req_len = call i64 @strlen(ptr %req)
  %req_i32 = trunc i64 %req_len to i32
  %use_tls = icmp eq i32 %is_tls, 1
  br i1 %use_tls, label %tls_path, label %plain_path
tls_path:
  %ssl_ok = call i32 @__net_ensure_ssl()
  %s_ready = icmp eq i32 %ssl_ok, 1
  br i1 %s_ready, label %tls_conn, label %fail_close
tls_conn:
  %fm = load ptr, ptr @__fn_tls_method
  %meth = call ptr %fm()
  %fc = load ptr, ptr @__fn_ctx_new
  %ctx = call ptr %fc(ptr %meth)
  %fsn = load ptr, ptr @__fn_ssl_new
  %ssl = call ptr %fsn(ptr %ctx)
  %fsf = load ptr, ptr @__fn_ssl_fd
  call i32 %fsf(ptr %ssl, i32 %fd)
  %fsc = load ptr, ptr @__fn_ssl_ctrl
  call i64 %fsc(ptr %ssl, i32 55, i64 0, ptr %host)
  %fconn = load ptr, ptr @__fn_ssl_conn
  %crc = call i32 %fconn(ptr %ssl)
  %cok = icmp eq i32 %crc, 1
  br i1 %cok, label %tls_write, label %tls_fail
tls_write:
  %fwr = load ptr, ptr @__fn_ssl_wr
  call i32 %fwr(ptr %ssl, ptr %req, i32 %req_i32)
  call void @free(ptr %req)
  br label %recv_init
plain_path:
  call i64 @__net_tcp_send(i32 %fd, ptr %req)
  call void @free(ptr %req)
  br label %recv_init
recv_init:
  %ssl_phi = phi ptr [ %ssl, %tls_write ], [ null, %plain_path ]
  %ctx_phi = phi ptr [ %ctx, %tls_write ], [ null, %plain_path ]
  %cap = alloca i64
  store i64 65536, ptr %cap
  %len_p = alloca i64
  store i64 0, ptr %len_p
  %buf_p = alloca ptr
  %b0 = call ptr @malloc(i64 65536)
  store ptr %b0, ptr %buf_p
  br label %rd_loop
rd_loop:
  %cur_len = load i64, ptr %len_p
  %cur_cap = load i64, ptr %cap
  %rem = sub i64 %cur_cap, %cur_len
  %need_grow = icmp sle i64 %rem, 4096
  br i1 %need_grow, label %grow, label %do_recv
grow:
  %new_cap = mul i64 %cur_cap, 2
  %old_buf = load ptr, ptr %buf_p
  %new_buf = call ptr @realloc(ptr %old_buf, i64 %new_cap)
  store ptr %new_buf, ptr %buf_p
  store i64 %new_cap, ptr %cap
  br label %do_recv
do_recv:
  %cur_b = load ptr, ptr %buf_p
  %cur_l = load i64, ptr %len_p
  %cur_c = load i64, ptr %cap
  %avail = sub i64 %cur_c, %cur_l
  %avail1 = sub i64 %avail, 1
  %dst = getelementptr inbounds i8, ptr %cur_b, i64 %cur_l
  %is_ssl_r = icmp ne ptr %ssl_phi, null
  br i1 %is_ssl_r, label %rd_ssl, label %rd_plain
rd_ssl:
  %frd = load ptr, ptr @__fn_ssl_rd
  %av32 = trunc i64 %avail1 to i32
  %rn32 = call i32 %frd(ptr %ssl_phi, ptr %dst, i32 %av32)
  %rn_s = sext i32 %rn32 to i64
  br label %rd_chk
rd_plain:
  %rn_p = call i64 @recv(i32 %fd, ptr %dst, i64 %avail1, i32 0)
  br label %rd_chk
rd_chk:
  %rn = phi i64 [ %rn_s, %rd_ssl ], [ %rn_p, %rd_plain ]
  %got = icmp sgt i64 %rn, 0
  br i1 %got, label %adv, label %done
adv:
  %nl = add i64 %cur_l, %rn
  store i64 %nl, ptr %len_p
  br label %rd_loop
done:
  %is_ssl_d = icmp ne ptr %ssl_phi, null
  br i1 %is_ssl_d, label %cleanup_ssl, label %cleanup_fd
cleanup_ssl:
  %ffree = load ptr, ptr @__fn_ssl_free
  call void %ffree(ptr %ssl_phi)
  %fcfree = load ptr, ptr @__fn_ctx_free
  call void %fcfree(ptr %ctx_phi)
  br label %cleanup_fd
cleanup_fd:
  call i32 @close(i32 %fd)
  %fb = load ptr, ptr %buf_p
  %fl = load i64, ptr %len_p
  %ep = getelementptr inbounds i8, ptr %fb, i64 %fl
  store i8 0, ptr %ep
  %st_code = call i32 @__net_parse_status(ptr %fb)
  %b_ptr = call ptr @__net_strip_headers(ptr %fb)
  %r0 = insertvalue %__HttpResp undef, i32 %st_code, 0
  %r1 = insertvalue %__HttpResp %r0, ptr %b_ptr, 1
  %r2 = insertvalue %__HttpResp %r1, ptr %fb, 2
  ret %__HttpResp %r2
tls_fail:
  %ff2 = load ptr, ptr @__fn_ssl_free
  call void %ff2(ptr %ssl)
  %fcf2 = load ptr, ptr @__fn_ctx_free
  call void %fcf2(ptr %ctx)
  call void @free(ptr %req)
  call i32 @close(i32 %fd)
  br label %fail
fail_close:
  call void @free(ptr %req)
  call i32 @close(i32 %fd)
  br label %fail
fail:
  %e0 = insertvalue %__HttpResp undef, i32 0, 0
  %e1 = insertvalue %__HttpResp %e0, ptr @.str_empty, 1
  %e2 = insertvalue %__HttpResp %e1, ptr @.str_empty, 2
  ret %__HttpResp %e2
}

define internal ptr @__net_http_get_url(ptr %url) {
  %r = call %__HttpResp @__net_http_request(ptr @.str_m_get, ptr %url, ptr @.str_empty, ptr @.str_empty)
  %b = extractvalue %__HttpResp %r, 1
  ret ptr %b
}

define internal ptr @__net_http_get(ptr %host, i32 %port, ptr %path) {
  %ubuf = alloca [1536 x i8]
  call i32 (ptr, i64, ptr, ...) @snprintf(ptr %ubuf, i64 1536, ptr @.fmt_make_url, ptr %host, i32 %port, ptr %path)
  %r = call %__HttpResp @__net_http_request(ptr @.str_m_get, ptr %ubuf, ptr @.str_empty, ptr @.str_empty)
  %b = extractvalue %__HttpResp %r, 1
  ret ptr %b
}

define internal ptr @__net_http_post_url(ptr %url, ptr %body) {
  %r = call %__HttpResp @__net_http_request(ptr @.str_m_post, ptr %url, ptr @.str_hdr_txt, ptr %body)
  %b = extractvalue %__HttpResp %r, 1
  ret ptr %b
}

define internal void @__net_http_reply(i32 %fd, ptr %body) {
entry:
  %blen = call i64 @strlen(ptr %body)
  %rsize = add i64 %blen, 512
  %resp = call ptr @malloc(i64 %rsize)
  call i32 (ptr, i64, ptr, ...) @snprintf(ptr %resp, i64 %rsize, ptr @.fmt_http_reply, i64 %blen, ptr %body)
  call i64 @__net_tcp_send(i32 %fd, ptr %resp)
  call void @free(ptr %resp)
  ret void
}

define internal ptr @__net_client_new() {
  %c = call ptr @malloc(i64 8)
  %h = call ptr @malloc(i64 1)
  store i8 0, ptr %h
  store ptr %h, ptr %c
  ret ptr %c
}

define internal void @__net_client_set_header(ptr %c, ptr %k, ptr %v) {
  %old = load ptr, ptr %c
  %ol = call i64 @strlen(ptr %old)
  %kl = call i64 @strlen(ptr %k)
  %vl = call i64 @strlen(ptr %v)
  %s1 = add i64 %ol, %kl
  %s2 = add i64 %s1, %vl
  %tot = add i64 %s2, 16
  %nb = call ptr @malloc(i64 %tot)
  call i32 (ptr, i64, ptr, ...) @snprintf(ptr %nb, i64 %tot, ptr @.fmt_add_hdr, ptr %old, ptr %k, ptr %v)
  call void @free(ptr %old)
  store ptr %nb, ptr %c
  ret void
}

define internal %__HttpResp @__net_client_req(ptr %c, ptr %method, ptr %url, ptr %body) {
  %hdrs = load ptr, ptr %c
  %r = call %__HttpResp @__net_http_request(ptr %method, ptr %url, ptr %hdrs, ptr %body)
  ret %__HttpResp %r
}
