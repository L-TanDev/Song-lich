#!/bin/zsh
# Build a signed Release for use on the Mac that builds it.
# Xcode and an existing signing identity must already be configured.
set -euo pipefail

songlich_usage() {
  cat <<'USAGE'
Song lịch — tạo bản Release dùng trên máy đã build

  zsh Scripts/release.sh [--team TEAMID] [--xcode /path/Xcode.app]
                        [--output /path/output-folder] [--check] [--nested-sandbox]

--team    Team ID 10 ký tự từ Xcode. Nếu bỏ qua, đọc Team của target SongLich.
--xcode   Chọn Xcode cho lệnh này, không đổi xcode-select của hệ thống.
--output  Thư mục mới để lưu SongLich.app và SongLich.app.zip.
--check   Chỉ kiểm tra Xcode, chứng chỉ và cấu hình Team; không build.
--nested-sandbox  Dùng khi trình biên dịch đang chạy trong sandbox của công cụ khác.

Ví dụ:
  zsh Scripts/release.sh --check
  zsh Scripts/release.sh --team ABCDE12345

Thiết lập Xcode và chứng chỉ ký trước theo RELEASE.md.
USAGE
}

songlich_die() { print -u2 -r -- "Lỗi: $1"; exit "${2:-1}"; }

songlich_project_dir="$(cd -- "$(dirname -- "$0")/.." && pwd)"
songlich_team=""
songlich_developer_dir="${DEVELOPER_DIR:-}"
songlich_output=""
songlich_check_only=0
songlich_nested_sandbox=0

while (( $# )); do
  case "$1" in
    --team|--xcode|--output)
      (( $# >= 2 )) || songlich_die "Thiếu giá trị cho $1" 2
      case "$1" in
        --team) songlich_team="$2" ;;
        --xcode)
          songlich_developer_dir="$2"
          if [[ "$songlich_developer_dir" == *.app ]]; then
            songlich_developer_dir="$songlich_developer_dir/Contents/Developer"
          fi
          ;;
        --output) songlich_output="$2" ;;
      esac
      shift 2
      ;;
    --check) songlich_check_only=1; shift ;;
    --nested-sandbox) songlich_nested_sandbox=1; shift ;;
    --help|-h) songlich_usage; exit 0 ;;
    *) songlich_die "Tham số không nhận diện: $1. Dùng --help để xem hướng dẫn." 2 ;;
  esac
done

songlich_valid_team() {
  [[ ${#1} -eq 10 && "$1" != *[^A-Z0-9]* ]]
}
if [[ -n "$songlich_team" ]] && ! songlich_valid_team "$songlich_team"; then
  songlich_die "Team ID phải có đúng 10 ký tự A–Z hoặc 0–9." 2
fi

songlich_scratch="$(mktemp -d "${TMPDIR:-/tmp}/songlich-release.XXXXXX")"
songlich_stage=""
songlich_cleanup() {
  if [[ -n "$songlich_stage" && -d "$songlich_stage" ]]; then rm -rf -- "$songlich_stage"; fi
  rm -rf -- "$songlich_scratch"
}
trap songlich_cleanup EXIT

if [[ -z "$songlich_developer_dir" ]]; then
  if [[ -d /Applications/Xcode.app/Contents/Developer ]]; then
    songlich_developer_dir=/Applications/Xcode.app/Contents/Developer
  else
    songlich_developer_dir="$(/usr/bin/xcode-select -p 2>/dev/null || true)"
  fi
fi
songlich_xcodebuild() { DEVELOPER_DIR="$songlich_developer_dir" /usr/bin/xcodebuild "$@"; }

songlich_missing=0
if [[ -z "$songlich_developer_dir" ]] || ! songlich_xcodebuild -version >"$songlich_scratch/xcode.txt" 2>&1; then
  print -u2 -r -- "Chưa có Xcode đầy đủ sẵn sàng để build. Cài và mở Xcode để hoàn tất thiết lập."
  songlich_missing=1
else
  cat "$songlich_scratch/xcode.txt"
fi

/usr/bin/security find-identity -v -p codesigning >"$songlich_scratch/identities.txt" 2>/dev/null || true
songlich_identity_count="$(/usr/bin/awk '/valid identities found/ {print $1}' "$songlich_scratch/identities.txt")"
if [[ -z "$songlich_identity_count" || "$songlich_identity_count" == 0 ]]; then
  print -u2 -r -- "Công cụ dòng lệnh chưa thấy chứng chỉ ký hợp lệ. Nếu Xcode đã có Apple Development, dùng quy trình Archive trong Xcode theo RELEASE.md."
  songlich_missing=1
fi
if (( songlich_missing )); then
  songlich_die "Chưa tạo bản Release. Xem RELEASE.md rồi chạy lại lệnh này." 3
fi

if [[ -z "$songlich_team" ]]; then
  if ! songlich_xcodebuild -project "$songlich_project_dir/SongLich.xcodeproj" \
      -target SongLich -configuration Release -showBuildSettings \
      >"$songlich_scratch/settings.txt" 2>"$songlich_scratch/settings-error.txt"; then
    cat "$songlich_scratch/settings-error.txt" >&2
    songlich_die "Không đọc được cấu hình Xcode. Mở project trong Xcode và hoàn tất thiết lập Signing." 3
  fi
  songlich_team="$(/usr/bin/awk '$1 == "DEVELOPMENT_TEAM" && $2 == "=" {print $3; exit}' "$songlich_scratch/settings.txt")"
fi
songlich_valid_team "$songlich_team" || songlich_die "Chưa có Team ID. Chọn Team trong Xcode hoặc truyền --team TEAMID." 3
print -r -- "Team dùng chung cho app và widget: $songlich_team"
if (( songlich_check_only )); then
  print -r -- "Các điều kiện ban đầu đã đủ. Xcode sẽ kiểm tra chứng chỉ của Team khi archive."
  exit 0
fi

if [[ -z "$songlich_output" ]]; then
  songlich_output="$songlich_project_dir/../SongLich-Release-$(date +%Y%m%d-%H%M%S)"
elif [[ "$songlich_output" != /* ]]; then
  songlich_output="$(pwd)/$songlich_output"
fi
while [[ "$songlich_output" != / && "$songlich_output" == */ ]]; do
  songlich_output="${songlich_output%/}"
done
[[ ! -e "$songlich_output" ]] || songlich_die "Thư mục đích đã tồn tại: $songlich_output. Chọn thư mục mới bằng --output." 2

print -r -- "Kiểm tra lõi lịch…"
zsh "$songlich_project_dir/Scripts/check-core.sh"

print -r -- "Archive cấu hình Release…"
songlich_archive="$songlich_scratch/SongLich.xcarchive"
songlich_log="$songlich_project_dir/../SongLich-Release-build.log"
songlich_extra_build_args=()
if (( songlich_nested_sandbox )); then
  songlich_extra_build_args+=('OTHER_SWIFT_FLAGS=$(inherited) -disable-sandbox')
fi
if ! songlich_xcodebuild -project "$songlich_project_dir/SongLich.xcodeproj" \
    -scheme "SongLich Release" -configuration Release \
    -destination 'generic/platform=macOS' \
    -archivePath "$songlich_archive" \
    -derivedDataPath "$songlich_scratch/DerivedData" \
    "DEVELOPMENT_TEAM=$songlich_team" \
    "CLANG_MODULE_CACHE_PATH=$songlich_scratch/ModuleCache" \
    "MODULE_CACHE_DIR=$songlich_scratch/ModuleCache" \
    "${songlich_extra_build_args[@]}" \
    archive 2>&1 | tee "$songlich_log"; then
  songlich_die "Archive thất bại. Log: $songlich_log" 4
fi

songlich_app="$songlich_archive/Products/Applications/SongLich.app"
songlich_widget="$songlich_app/Contents/PlugIns/SongLichWidget.appex"
[[ -d "$songlich_app" && -d "$songlich_widget" ]] || songlich_die "Archive thiếu app hoặc WidgetKit extension." 4
/usr/bin/codesign --verify --deep --strict --verbose=2 "$songlich_app"

songlich_read_plist() { /usr/libexec/PlistBuddy -c "Print :$2" "$1"; }
songlich_app_group="$(songlich_read_plist "$songlich_app/Contents/Info.plist" SongLichAppGroup)"
songlich_widget_group="$(songlich_read_plist "$songlich_widget/Contents/Info.plist" SongLichAppGroup)"
[[ "$songlich_app_group" == "$songlich_widget_group" && "$songlich_app_group" == "$songlich_team".* ]] \
  || songlich_die "App Group của app/widget không khớp với Team đã chọn." 4

songlich_index=0
for songlich_bundle in "$songlich_app" "$songlich_widget"; do
  songlich_entitlements="$songlich_scratch/entitlements-$songlich_index.plist"
  /usr/bin/codesign --display --entitlements - --xml "$songlich_bundle" \
    >"$songlich_entitlements" 2>"$songlich_scratch/codesign-$songlich_index.txt"
  if [[ ! -s "$songlich_entitlements" ]] || ! /usr/bin/plutil -lint "$songlich_entitlements" >/dev/null 2>&1; then
    cat "$songlich_scratch/codesign-$songlich_index.txt" >&2
    songlich_die "Không trích xuất được entitlements hợp lệ của bản build." 4
  fi
  songlich_signed_group="$(songlich_read_plist "$songlich_entitlements" 'com.apple.security.application-groups:0')"
  [[ "$songlich_signed_group" == "$songlich_app_group" ]] || songlich_die "Chữ ký thiếu App Group cần thiết: $songlich_bundle" 4
  songlich_signed_team="$(/usr/bin/codesign --display --verbose=4 "$songlich_bundle" 2>&1 | /usr/bin/sed -n 's/^TeamIdentifier=//p')"
  [[ "$songlich_signed_team" == "$songlich_team" ]] || songlich_die "Team của chữ ký không khớp: $songlich_bundle" 4
  songlich_index=$((songlich_index + 1))
done

songlich_parent="$(dirname -- "$songlich_output")"
mkdir -p -- "$songlich_parent"
songlich_stage="$(mktemp -d "$songlich_parent/.songlich-stage.XXXXXX")"
/usr/bin/ditto "$songlich_app" "$songlich_stage/SongLich.app"
/usr/bin/codesign --verify --deep --strict "$songlich_stage/SongLich.app"
/usr/bin/ditto -c -k --sequesterRsrc --keepParent "$songlich_stage/SongLich.app" "$songlich_stage/SongLich.app.zip"
songlich_version="$(songlich_read_plist "$songlich_app/Contents/Info.plist" CFBundleShortVersionString)"
{
  print -r -- "Song lịch $songlich_version — Release dùng trên máy đã build"
  print -r -- "Team: $songlich_team"
  print -r -- "App Group: $songlich_app_group"
  print -r -- "Ngày build: $(date -u '+%Y-%m-%d %H:%M:%S UTC')"
  print -r -- ""
  print -r -- "Cài: chép nguyên SongLich.app vào Applications, mở app, rồi thêm Song lịch từ Edit Widgets."
  print -r -- "Bản này được ký để dùng cục bộ; chưa thực hiện notarization để phân phối cho người khác."
} >"$songlich_stage/INSTALL.txt"
mv -- "$songlich_stage" "$songlich_output"
songlich_stage=""
print -r -- "Đã tạo bản Release: $songlich_output/SongLich.app"
print -r -- "Gói ứng dụng: $songlich_output/SongLich.app.zip"
