using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace RotaZeka.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class FixUserVisitedPlaceKey : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Users_Email",
                table: "Users");

            migrationBuilder.AddColumn<Guid>(
                name: "AppUserId",
                table: "UserVisitedPlaces",
                type: "uuid",
                nullable: true);

            migrationBuilder.AlterColumn<string>(
                name: "Email",
                table: "Users",
                type: "text",
                nullable: false,
                oldClrType: typeof(string),
                oldType: "character varying(200)",
                oldMaxLength: 200);

            migrationBuilder.AddColumn<int>(
                name: "CityId1",
                table: "Places",
                type: "integer",
                nullable: true);

            migrationBuilder.CreateIndex(
                name: "IX_UserVisitedPlaces_AppUserId",
                table: "UserVisitedPlaces",
                column: "AppUserId");

            migrationBuilder.CreateIndex(
                name: "IX_Places_CityId1",
                table: "Places",
                column: "CityId1");

            migrationBuilder.AddForeignKey(
                name: "FK_Places_Cities_CityId1",
                table: "Places",
                column: "CityId1",
                principalTable: "Cities",
                principalColumn: "Id");

            migrationBuilder.AddForeignKey(
                name: "FK_UserVisitedPlaces_Users_AppUserId",
                table: "UserVisitedPlaces",
                column: "AppUserId",
                principalTable: "Users",
                principalColumn: "Id");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_Places_Cities_CityId1",
                table: "Places");

            migrationBuilder.DropForeignKey(
                name: "FK_UserVisitedPlaces_Users_AppUserId",
                table: "UserVisitedPlaces");

            migrationBuilder.DropIndex(
                name: "IX_UserVisitedPlaces_AppUserId",
                table: "UserVisitedPlaces");

            migrationBuilder.DropIndex(
                name: "IX_Places_CityId1",
                table: "Places");

            migrationBuilder.DropColumn(
                name: "AppUserId",
                table: "UserVisitedPlaces");

            migrationBuilder.DropColumn(
                name: "CityId1",
                table: "Places");

            migrationBuilder.AlterColumn<string>(
                name: "Email",
                table: "Users",
                type: "character varying(200)",
                maxLength: 200,
                nullable: false,
                oldClrType: typeof(string),
                oldType: "text");

            migrationBuilder.CreateIndex(
                name: "IX_Users_Email",
                table: "Users",
                column: "Email",
                unique: true);
        }
    }
}
