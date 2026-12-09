BEGIN {
        top = TOP;
	delete device_counts;
	delete devices;
}
FILENAME != last_file {
	AddDeviceCounts(subckt);
        split(FILENAME, path, "/");
        sub(/.ext$/, "", path[length(path)]);
        subckt = path[length(path)];
        subckts[subckt] = 0;
        last_file = FILENAME;
}
/^device / {
	devices[$3] += 1;
}
/^use / {
        subcells[subckt, $2] += 1;
        subckts[subckt] += 1;
}
END {
	AddDeviceCounts(subckt);
        print top;
        PrintHierarchy(top, "");
}
function AddDeviceCounts(subckt) {
	if ( subckt == "" ) return;
	device_string = "";
	for ( model in devices ) {
		device_string = device_string " " model ":" devices[model] ;
	}
	device_counts[subckt] = "(" device_string " )";
	delete devices;
}
function PrintHierarchy(subckt, prefix, instance, tokens) {
        for ( instance in subcells ) {
                split(instance, tokens, SUBSEP);
                if ( tokens[1] == subckt && ( device_counts[tokens[2]] != "( )" || subckts[tokens[2]] > 0 ) ) {
                        print prefix, tokens[2], subcells[instance], device_counts[tokens[2]];
                        PrintHierarchy(tokens[2], prefix " ");
                }
        }
}
