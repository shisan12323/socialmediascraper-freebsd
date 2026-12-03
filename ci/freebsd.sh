#!/bin/sh
set -eu
task_root=$(pwd)
test -f "$task_root/port/Makefile"
uname -a
freebsd-version
node --version
npm --version
pkg query '%n %v' node22 npm-node22

git clone --quiet --depth=1 https://github.com/freebsd/freebsd-ports.git /usr/ports
git -C /usr/ports fetch --quiet --depth=1 origin d3ea761b291eab81a9d05cc179f74a9e3e54e666
git -C /usr/ports checkout --quiet --detach d3ea761b291eab81a9d05cc179f74a9e3e54e666
test "$(git -C /usr/ports rev-parse HEAD)" = d3ea761b291eab81a9d05cc179f74a9e3e54e666
portdir=/usr/ports/net/socialmediascraper-mcp
test ! -e "$portdir"
mkdir -p "$portdir"
cp -R "$task_root/port/." "$portdir/"
workroot=/tmp/socialmediascraper-port-work
pkgroot=/tmp/socialmediascraper-port-packages
mkdir -p "$workroot" "$pkgroot"
portmake() {
    make -C "$portdir" BATCH=yes WRKDIRPREFIX="$workroot" PACKAGES="$pkgroot" "$@"
}
# Generate distinfo using the native framework, then bind all original inputs.
portmake makesum
distdir="$(portmake -V DISTDIR)/$(portmake -V DIST_SUBDIR)"
test "$(sha256 -q "$distdir/socialmediascraper-mcp-0.1.1.tgz")" = 98d24faf67114de1596645e40f5808fe514c0acec27a0b8c410aa735439fcc0e
test "$(sha256 -q "$distdir/npm-shrinkwrap.json")" = 3668fd9e3a8b40dd516329dcb7929032765f7bdc87f00fb51d0c372895a0997f
test "$(sha256 -q "$distdir/smoke.cjs")" = ee67d4e7e003aeb912f4c802261c9c9a1b1c4255033247529ee7df7c1798a74c
printf '%s\n' FREEBSD_ORIGINAL_THREE_RESOURCE_HASHES_OK
portmake extract
source_dir=$(portmake -V WRKSRC)
# Bounded read-only diagnostics: the ci error otherwise hides loadVirtual's cause.
node - "$source_dir" <<'JS'
const fs=require('node:fs'),path=require('node:path'),crypto=require('node:crypto');
const p=process.argv[2],b=fs.readFileSync(path.join(p,'npm-shrinkwrap.json'));
if(crypto.createHash('sha256').update(b).digest('hex')!=='3668fd9e3a8b40dd516329dcb7929032765f7bdc87f00fb51d0c372895a0997f')throw Error('source lock SHA changed');
if(!fs.readFileSync(path.join(p,'package-lock.json')).equals(b))throw Error('compatibility alias differs from original');
console.log('FREEBSD_SOURCE_LOCK_PRESENT version='+JSON.parse(b).lockfileVersion+' directory='+p);
const Arborist=require('/usr/local/lib/node_modules/npm/node_modules/@npmcli/arborist');
new Arborist({path:p,packageLock:true,offline:true,ignoreScripts:true}).loadVirtual().then(()=>console.log('FREEBSD_NATIVE_NPM_LOAD_VIRTUAL_OK')).catch(e=>{console.error('FREEBSD_NATIVE_NPM_LOAD_VIRTUAL_ERROR '+e.stack);process.exitCode=1;});
JS
portmake stage
portmake makeplist > "$portdir/pkg-plist.generated"
# Native makeplist deliberately emits this non-file review sentinel. Remove
# only that exact line, then validate every remaining payload path and run the
# full native check-plist after a clean stage rebuild.
sed '\|^/you/have/to/check/what/makeplist/gives/you$|d' "$portdir/pkg-plist.generated" > "$portdir/pkg-plist"
node - "$portdir/pkg-plist" <<'JS'
const fs=require('node:fs');
const lines=fs.readFileSync(process.argv[2],'utf8').trim().split('\n');
for(const l of lines){if(l.startsWith('@comment '))continue;if(l==='bin/socialmediascraper-mcp'||l.startsWith('libexec/socialmediascraper-mcp/')||l.startsWith('@dir libexec/socialmediascraper-mcp/'))continue;throw Error('Unexpected staged payload path: '+l);}
if(!lines.includes('libexec/socialmediascraper-mcp/package-lock.json')||!lines.includes('libexec/socialmediascraper-mcp/src/cli.js'))throw Error('Incomplete inventory');
console.log('FREEBSD_REVIEWED_NATIVE_PLIST paths='+lines.length);
JS
rm "$portdir/pkg-plist.generated"
test -s "$portdir/pkg-plist"
portmake clean
export DEVELOPER=yes
# Every npm dependency was fetched explicitly; subsequent build uses --offline.
# This is not a claim of a kernel-level network sandbox.
portmake stage stage-qa check-plist test package
git -C /usr/ports add net/socialmediascraper-mcp/Makefile net/socialmediascraper-mcp/distinfo net/socialmediascraper-mcp/pkg-descr net/socialmediascraper-mcp/pkg-message net/socialmediascraper-mcp/pkg-plist net/socialmediascraper-mcp/files/socialmediascraper-mcp.in net/socialmediascraper-mcp/files/socialmediascraper-mcp-source-test.in
(cd "$portdir" && portlint -AC)
printf '%s\n' FREEBSD_NATIVE_STAGE_QA_PLIST_SOURCE_TEST_PACKAGE_LINT_OK

original=/tmp/socialmediascraper-original-source
mkdir -p "$original"
tar -xzf "$distdir/socialmediascraper-mcp-0.1.1.tgz" -C "$original"
node - "$original/package" /tmp/socialmediascraper-original-hashes.json <<'JS'
const fs=require('node:fs'),path=require('node:path'),crypto=require('node:crypto');
const root=process.argv[2],out=process.argv[3],hashes={};
function walk(dir){for(const e of fs.readdirSync(dir,{withFileTypes:true})){const p=path.join(dir,e.name);if(e.isDirectory())walk(p);else if(e.isFile())hashes[path.relative(root,p)]=crypto.createHash('sha256').update(fs.readFileSync(p)).digest('hex');else throw Error('Unexpected source file type');}}
walk(root);if(Object.keys(hashes).length!==13)throw Error('Expected13sourcefiles');fs.writeFileSync(out,JSON.stringify(hashes));
JS
portmake install
prefix=$(portmake -V PREFIX)
app="$prefix/libexec/socialmediascraper-mcp"
node "$task_root/ci/verify-installed.cjs" "$app" /tmp/socialmediascraper-original-hashes.json
node "$distdir/smoke.cjs" "$prefix/bin/socialmediascraper-mcp"
printf '%s\n' FREEBSD_MAKE_INSTALL_AND_INSTALLED_MCP18_OK
portmake deinstall
test ! -e "$prefix/bin/socialmediascraper-mcp"
test ! -e "$app"
printf '%s\n' FREEBSD_NATIVE_DEINSTALL_OK

# Native repackage removes the package cookie and plist, forcing a fresh package.
pw useradd -n porttest -m -s /bin/sh
chown -R porttest:porttest "$portdir" "$workroot" "$pkgroot"
su porttest -c "make -C '$portdir' BATCH=yes WRKDIRPREFIX='$workroot' PACKAGES='$pkgroot' repackage"
pkgfile=$(portmake -V PKGFILE)
test -f "$pkgfile"
test "$(stat -f %Su "$pkgfile")" = porttest
printf '%s\n' FREEBSD_UNPRIVILEGED_REPACKAGE_OK
pkg add "$pkgfile"
node "$task_root/ci/verify-installed.cjs" "$app" /tmp/socialmediascraper-original-hashes.json
node "$distdir/smoke.cjs" "$prefix/bin/socialmediascraper-mcp"
printf '%s\n' FREEBSD_PKG_ADD_AND_INSTALLED_MCP18_OK
pkg delete -y "$(portmake -V PKGNAME)"
test ! -e "$prefix/bin/socialmediascraper-mcp"
test ! -e "$app"
printf '%s\n' FREEBSD_PKG_DELETE_CLEANUP_OK

# Only public recipe/distinfo/plist data is serialized, never tokens or VM keys.
node - "$portdir" <<'JS'
const fs=require('node:fs'),path=require('node:path'),crypto=require('node:crypto');
for(const file of ['Makefile','distinfo','pkg-plist']){const b=fs.readFileSync(path.join(process.argv[2],file)),s=b.toString('base64');console.log(`FREEBSD_RECIPE_FILE path=${file} bytes=${b.length} sha256=${crypto.createHash('sha256').update(b).digest('hex')}`);for(let i=0;i<s.length;i+=2400)console.log(`FREEBSD_RECIPE_DATA path=${file} chunk=${String(i/2400).padStart(4,'0')} ${s.slice(i,i+2400)}`);console.log(`FREEBSD_RECIPE_FILE_END path=${file}`);}
JS
printf '%s\n' FREEBSD_COMPLETE_VALIDATION_OK
