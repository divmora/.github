#!/usr/bin/env bash
# Scans one image on each platform with Trivy (see action.yml).
#
#   SCAN_IMAGE       image reference in a registry, or
#   SCAN_OCI_LAYOUT  OCI layout directory written by buildx
#   SCAN_PLATFORMS   comma-separated, e.g. linux/amd64,linux/arm64
#   SCAN_MODE        fail | warn
#
# A .trivyignore file in the working directory lists CVEs to leave out.
# Exit codes: 0 no findings (or warn), 1 findings, 2 the scan itself failed.
set -euo pipefail

die() {
	echo "::error::image scan: $*"
	exit 2
}

case "${SCAN_MODE:-}" in
fail | warn) ;;
*) die "mode must be 'fail' or 'warn', not '${SCAN_MODE:-}'" ;;
esac
if [ -n "${SCAN_IMAGE:-}" ] && [ -n "${SCAN_OCI_LAYOUT:-}" ]; then
	die "set image or oci-layout, not both"
elif [ -z "${SCAN_IMAGE:-}${SCAN_OCI_LAYOUT:-}" ]; then
	die "set image or oci-layout"
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
summary=${GITHUB_STEP_SUMMARY:-/dev/null}
found=0

# Trivy ignores --platform for an OCI layout and scans the first image in it.
# So each platform gets its own index.json that names only its manifest, next
# to a link to the shared blobs.
platform_layout() {
	local platform=$1 dir=$2 layout index manifest
	layout=$(cd "$SCAN_OCI_LAYOUT" && pwd)
	index="$layout/index.json"
	# A multi-platform build nests the platform list one level down.
	if [ "$(jq -r '.manifests[0].mediaType' "$index")" = "application/vnd.oci.image.index.v1+json" ]; then
		index="$layout/blobs/$(jq -r '.manifests[0].digest | sub(":"; "/")' "$index")"
	fi
	manifest=$(jq -c --arg p "$platform" '
		[.manifests[] | select(.platform != null)
		 | select(($p == "\(.platform.os)/\(.platform.architecture)")
		       or ($p == "\(.platform.os)/\(.platform.architecture)/\(.platform.variant // "")"))][0] // empty' "$index")
	[ -n "$manifest" ] || return 1
	mkdir -p "$dir"
	ln -s "$layout/blobs" "$dir/blobs"
	cp "$layout/oci-layout" "$dir/"
	jq -n --argjson m "$manifest" '{schemaVersion: 2, manifests: [$m]}' >"$dir/index.json"
}

IFS=, read -ra platforms <<<"${SCAN_PLATFORMS:-}"
[ "${#platforms[@]}" -gt 0 ] || die "platforms is empty"

for platform in "${platforms[@]}"; do
	platform=${platform// /}
	name="$work/${platform//\//-}"
	if [ -n "${SCAN_OCI_LAYOUT:-}" ]; then
		platform_layout "$platform" "$name" || die "no $platform image in $SCAN_OCI_LAYOUT"
		target=(--input "$name")
		label="built image"
	else
		target=(--image-src remote --platform "$platform" "$SCAN_IMAGE")
		label=$SCAN_IMAGE
	fi

	trivy image --quiet --skip-version-check --scanners vuln --ignore-unfixed \
		--severity HIGH,CRITICAL --timeout 15m --format json --output "$name.json" \
		"${target[@]}" || die "Trivy could not scan $label ($platform)"

	# Never report on another platform than the one asked for.
	arch=$(jq -r '.Metadata.ImageConfig.architecture' "$name.json")
	[ "$arch" = "$(cut -d/ -f2 <<<"$platform")" ] || die "asked for $platform, Trivy scanned $arch"

	count=$(jq '[.Results[]?.Vulnerabilities[]?] | length' "$name.json")
	echo "::group::$label ($platform): $count fixable high or critical CVEs"
	trivy convert --quiet --format table "$name.json"
	echo "::endgroup::"

	{
		echo "### $label ($platform)"
		echo
		if [ "$count" -eq 0 ]; then
			echo "No high or critical CVE with a fix."
		else
			echo "| CVE | Severity | Package | Installed | Fixed in | Where |"
			echo "| --- | --- | --- | --- | --- | --- |"
			jq -r --arg dir "$name" '.Results[]? | (.Target | ltrimstr($dir) | ltrimstr(" ")) as $t | .Vulnerabilities[]?
				| "| \(.VulnerabilityID) | \(.Severity) | \(.PkgName) | \(.InstalledVersion) | \(.FixedVersion) | \($t) |"' "$name.json"
		fi
		echo
	} >>"$summary"

	if [ "$count" -gt 0 ]; then
		found=1
		level=error
		[ "$SCAN_MODE" = warn ] && level=warning
		cves=$(jq -r '[.Results[]?.Vulnerabilities[]? | "\(.VulnerabilityID) (\(.PkgName))"] | unique
			| .[:10] + (if length > 10 then ["and \(length - 10) more"] else [] end) | join(", ")' "$name.json")
		echo "::$level title=Image CVEs::$label ($platform): $cves. See the job summary."
	fi
done

if [ "$found" -eq 1 ] && [ "$SCAN_MODE" = fail ]; then
	exit 1
fi
